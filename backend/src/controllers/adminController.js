const Order = require('../models/Order');
const Food = require('../models/Food');
const User = require('../models/User');
const Voucher = require('../models/Voucher');
const { emitOrderUpdated } = require('../sockets/orderSocket');

// GET /api/admin/stats — Thống kê tổng quan doanh thu, đơn hàng, món bán chạy
exports.getDashboardStats = async (req, res) => {
  try {
    const startOfToday = new Date();
    startOfToday.setHours(0, 0, 0, 0);

    const [
      totalOrders,
      pendingOrders,
      preparingOrders,
      deliveringOrders,
      completedOrders,
      cancelledOrders,
      totalUsers,
      totalFoods,
      revenueAgg,
      todayStatsAgg,
      topFoods,
    ] = await Promise.all([
      Order.countDocuments(),
      Order.countDocuments({ status: 'pending' }),
      Order.countDocuments({ status: 'preparing' }),
      Order.countDocuments({ status: 'delivering' }),
      Order.countDocuments({ status: 'completed' }),
      Order.countDocuments({ status: 'cancelled' }),
      User.countDocuments({ role: 'user' }),
      Food.countDocuments(),
      Order.aggregate([
        { $match: { status: 'completed' } },
        { $group: { _id: null, totalRevenue: { $sum: '$totalAmount' } } },
      ]),
      Order.aggregate([
        { $match: { createdAt: { $gte: startOfToday } } },
        {
          $group: {
            _id: null,
            todayOrders: { $sum: 1 },
            todayRevenue: {
              $sum: {
                $cond: [{ $eq: ['$status', 'completed'] }, '$totalAmount', 0],
              },
            },
          },
        },
      ]),
      Order.aggregate([
        { $match: { status: 'completed' } },
        { $unwind: '$items' },
        {
          $group: {
            _id: '$items.food',
            name: { $first: '$items.name' },
            image: { $first: '$items.image' },
            totalSold: { $sum: '$items.quantity' },
            revenue: {
              $sum: { $multiply: ['$items.price', '$items.quantity'] },
            },
          },
        },
        { $sort: { totalSold: -1 } },
        { $limit: 5 },
      ]),
    ]);

    const totalRevenue = revenueAgg[0]?.totalRevenue || 0;
    const todayOrders = todayStatsAgg[0]?.todayOrders || 0;
    const todayRevenue = todayStatsAgg[0]?.todayRevenue || 0;

    return res.status(200).json({
      success: true,
      message: 'Lấy thống kê quản trị thành công',
      data: {
        totalRevenue,
        todayRevenue,
        todayOrders,
        totalUsers,
        totalFoods,
        ordersByStatus: {
          total: totalOrders,
          pending: pendingOrders,
          preparing: preparingOrders,
          delivering: deliveringOrders,
          completed: completedOrders,
          cancelled: cancelledOrders,
        },
        topFoods,
      },
    });
  } catch (e) {
    return res.status(500).json({
      success: false,
      message: e.message || 'Lỗi server khi lấy thống kê quản trị',
    });
  }
};

// GET /api/admin/orders — Lấy tất cả đơn hàng của khách (có lọc theo status & phân trang)
exports.getAllOrders = async (req, res) => {
  try {
    const { status } = req.query;
    const page = Math.max(1, parseInt(req.query.page, 10) || 1);
    const limit = Math.max(1, parseInt(req.query.limit, 10) || 20);
    const skip = (page - 1) * limit;

    const filter = {};
    if (status) {
      filter.status = status;
    }

    const [orders, total] = await Promise.all([
      Order.find(filter)
        .populate('user', 'name phone email')
        .sort({ createdAt: -1 })
        .skip(skip)
        .limit(limit),
      Order.countDocuments(filter),
    ]);

    return res.status(200).json({
      success: true,
      message: 'Lấy danh sách đơn hàng thành công',
      total,
      page,
      totalPages: Math.ceil(total / limit),
      data: orders,
    });
  } catch (e) {
    return res.status(500).json({
      success: false,
      message: e.message || 'Lỗi server khi lấy danh sách đơn hàng',
    });
  }
};

// PUT /api/admin/orders/:id/status — Duyệt & cập nhật tiến trình đơn hàng
exports.updateOrderStatus = async (req, res) => {
  try {
    const { status, cancelReason } = req.body;
    const validStatuses = [
      'pending',
      'preparing',
      'delivering',
      'completed',
      'cancelled',
    ];

    if (!status || !validStatuses.includes(status)) {
      return res.status(400).json({
        success: false,
        message: 'Trạng thái đơn hàng không hợp lệ',
      });
    }

    const order = await Order.findById(req.params.id);
    if (!order) {
      return res.status(404).json({
        success: false,
        message: 'Không tìm thấy đơn hàng',
      });
    }

    // Không cho duyệt/hoàn tất đơn thanh toán online khi khách chưa thanh toán
    if (
      order.paymentMethod !== 'cash' &&
      order.paymentStatus !== 'paid' &&
      status !== 'cancelled'
    ) {
      return res.status(400).json({
        success: false,
        message: 'Khách hàng chưa thanh toán đơn online này, không thể duyệt đơn',
      });
    }

    const previousStatus = order.status;
    order.status = status;

    if (status === 'completed') {
      order.paymentStatus = 'paid';
    }

    if (status === 'cancelled') {
      order.cancelReason = cancelReason || 'Quán đã hủy đơn hàng';
      if (previousStatus !== 'cancelled' && order.voucherCode) {
        await Voucher.findOneAndUpdate(
          { code: order.voucherCode, usedCount: { $gt: 0 } },
          { $inc: { usedCount: -1 } }
        );
      }
    }

    await order.save();

    const populatedOrder = await Order.findById(order._id).populate(
      'user',
      'name phone email'
    );
    emitOrderUpdated(populatedOrder || order);

    return res.status(200).json({
      success: true,
      message: 'Cập nhật trạng thái đơn hàng thành công',
      data: order,
    });
  } catch (e) {
    return res.status(500).json({
      success: false,
      message: e.message || 'Lỗi server khi cập nhật trạng thái đơn hàng',
    });
  }
};

// GET /api/admin/users — Lấy danh sách người dùng
exports.getAllUsers = async (req, res) => {
  try {
    const users = await User.find()
      .select('-password')
      .sort({ createdAt: -1 });

    return res.status(200).json({
      success: true,
      message: 'Lấy danh sách người dùng thành công',
      total: users.length,
      data: users,
    });
  } catch (e) {
    return res.status(500).json({
      success: false,
      message: e.message || 'Lỗi server khi lấy danh sách người dùng',
    });
  }
};
