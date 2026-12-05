const Order = require('../models/Order');
const Voucher = require('../models/Voucher');
const { emitNewOrder, emitOrderUpdated } = require('../sockets/orderSocket');

exports.createOrder = async (req, res) => {
  try {
    const {
      items,
      deliveryAddress,
      needCutlery,
      subtotal,
      shippingFee,
      serviceFee,
      discountAmount,
      voucherCode,
      totalAmount,
      paymentMethod,
    } = req.body;

    if (!items || items == 0) {
      return res.status(400).json({
        success: false,
        message: 'Giỏ hàng của bạn đang trống, vui lòng chọn món trước khi đặt',
      });
    }

    if (!deliveryAddress || !deliveryAddress.address) {
      return res.status(400).json({
        success: false,
        message: 'Vui lòng cung cấp địa chỉ nhận hàng',
      });
    }

    const normalizedVoucherCode = voucherCode
      ? voucherCode.trim().toUpperCase()
      : '';

    const newOrder = await Order.create({
      user: req.user.id,
      items,
      deliveryAddress,
      needCutlery: needCutlery !== undefined ? needCutlery : true,
      subtotal,
      shippingFee: shippingFee ?? 16000,
      serviceFee: serviceFee ?? 0,
      discountAmount: discountAmount || 0,
      voucherCode: normalizedVoucherCode,
      totalAmount,
      paymentMethod: paymentMethod || 'cash',
      paymentStatus: 'pending',
      status: 'pending',
    });

    // Tăng lượt đã sử dụng của Voucher nếu đơn có áp mã
    if (normalizedVoucherCode) {
      await Voucher.findOneAndUpdate(
        { code: normalizedVoucherCode },
        { $inc: { usedCount: 1 } }
      );
    }

    const populatedOrder = await Order.findById(newOrder._id).populate(
      'user',
      'name phone email'
    );
    emitNewOrder(populatedOrder || newOrder);

    return res.status(201).json({
      success: true,
      message: 'Đặt đơn hàng thành công!',
      data: newOrder,
    });
  } catch (error) {
    return res.status(500).json({
      success: false,
      message: error.message || 'Lỗi server khi đặt đơn hàng',
    });
  }
};

exports.getMyOrders = async (req, res) => {
  try {
    const orders = await Order.find({
      user: req.user.id,
      isHiddenByUser: { $ne: true },
    }).sort({
      createdAt: -1,
    });
    return res.status(200).json({
      success: true,
      message: 'Lấy danh sách đơn hàng thành công',
      total: orders.length,
      data: orders,
    });
  } catch (e) {
    return res.status(500).json({
      success: false,
      message: e.message || 'Lỗi server khi lấy lịch sử đơn hàng',
    });
  }
};

exports.getOrderById = async (req, res) => {
  try {
    const order = await Order.findById(req.params.id)
      .populate('user', 'name phone email')
      .populate('items.food', 'name image price');
    if (!order) {
      return res.status(404).json({
        success: false,
        message: 'Không tìm thấy đơn hàng này',
      });
    }

    if (
      order.user._id.toString() !== req.user.id &&
      req.user.role !== 'admin'
    ) {
      return res.status(403).json({
        success: false,
        message: 'Bạn không có quyền xem đơn hàng này',
      });
    }
    return res.status(200).json({
      success: true,
      message: 'Lấy chi tiết đơn hàng thành công',
      data: order,
    });
  } catch (e) {
    return res.status(500).json({
      success: false,
      message: e.message || 'Lỗi server khi lấy chi tiết đơn hàng',
    });
  }
};

exports.cancelOrder = async (req, res) => {
  try {
    const { reason } = req.body;
    const order = await Order.findById(req.params.id);
    if (!order) {
      return res.status(404).json({
        success: false,
        message: 'Không tìm thấy đơn hàng',
      });
    }
    // Kiểm tra quyền sở hữu đơn
    if (order.user.toString() !== req.user.id && req.user.role !== 'admin') {
      return res.status(403).json({
        success: false,
        message: 'Bạn không có quyền hủy đơn hàng này',
      });
    }
    // Nghiệp vụ thực tế: Chỉ được hủy khi đơn còn đang 'pending' (chờ nhận)
    if (order.status !== 'pending') {
      return res.status(400).json({
        success: false,
        message:
          'Đơn hàng đã được quán chuẩn bị hoặc đang giao, không thể hủy!',
      });
    }
    order.status = 'cancelled';
    order.cancelReason = reason || 'Người dùng hủy đơn';
    await order.save();

    // Hoàn lại lượt sử dụng Voucher nếu đơn bị hủy có dùng mã
    if (order.voucherCode) {
      await Voucher.findOneAndUpdate(
        { code: order.voucherCode, usedCount: { $gt: 0 } },
        { $inc: { usedCount: -1 } }
      );
    }

    const populatedCancelled = await Order.findById(order._id).populate(
      'user',
      'name phone email'
    );
    emitOrderUpdated(populatedCancelled || order);

    return res.status(200).json({
      success: true,
      message: 'Hủy đơn hàng thành công',
      data: order,
    });
  } catch (e) {
    return res.status(500).json({
      success: false,
      message: e.message || 'Lỗi server khi hủy đơn hàng',
    });
  }
};

// Ẩn đơn hàng khỏi lịch sử người dùng (Soft delete, giữ nguyên doanh thu & đối soát)
exports.hideOrderFromHistory = async (req, res) => {
  try {
    const order = await Order.findById(req.params.id);
    if (!order) {
      return res.status(404).json({
        success: false,
        message: 'Không tìm thấy đơn hàng',
      });
    }

    if (order.user.toString() !== req.user.id) {
      return res.status(403).json({
        success: false,
        message: 'Bạn không có quyền thao tác trên đơn hàng này',
      });
    }

    if (order.status !== 'completed' && order.status !== 'cancelled') {
      return res.status(400).json({
        success: false,
        message: 'Chỉ có thể xóa lịch sử các đơn đã hoàn tất hoặc đã hủy',
      });
    }

    order.isHiddenByUser = true;
    await order.save();

    return res.status(200).json({
      success: true,
      message: 'Đã xóa đơn hàng khỏi lịch sử của bạn',
    });
  } catch (e) {
    return res.status(500).json({
      success: false,
      message: e.message || 'Lỗi server khi xóa lịch sử đơn hàng',
    });
  }
};

exports.confirmPayment = async (req, res) => {
  try {
    const order = await Order.findById(req.params.id);
    if (!order) {
      return res.status(404).json({
        success: false,
        message: 'Không tìm thấy đơn hàng',
      });
    }

    if (order.user.toString() !== req.user.id) {
      return res.status(403).json({
        success: false,
        message: 'Bạn không có quyền xác nhận thanh toán đơn hàng này',
      });
    }

    order.paymentStatus = 'paid';
    await order.save();

    const populatedOrder = await Order.findById(order._id).populate(
      'user',
      'name phone email'
    );
    emitOrderUpdated(populatedOrder || order);

    return res.status(200).json({
      success: true,
      message: 'Xác nhận thanh toán thành công',
      data: populatedOrder || order,
    });
  } catch (e) {
    return res.status(500).json({
      success: false,
      message: e.message || 'Lỗi server khi xác nhận thanh toán',
    });
  }
};
