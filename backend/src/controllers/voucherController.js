const Voucher = require('../models/Voucher');
const Order = require('../models/Order');

exports.createVoucher = async (req, res) => {
  try {
    const {
      code,
      title,
      description,
      discountType,
      discountValue,
      maxDiscountAmount,
      minOrderAmount,
      usageLimit,
      limitPerUser,
      startDate,
      endDate,
    } = req.body;

    if (!code) {
      return res.status(400).json({
        success: false,
        message: 'Vui lòng nhập mã voucher',
      });
    }

    const existingVoucher = await Voucher.findOne({
      code: code.trim().toUpperCase(),
    });
    if (existingVoucher) {
      return res.status(400).json({
        success: false,
        message: 'Mã voucher này đã tồn tại!',
      });
    }
    const newVoucher = await Voucher.create({
      code,
      title,
      description,
      discountType,
      discountValue,
      maxDiscountAmount,
      minOrderAmount,
      usageLimit,
      limitPerUser,
      startDate,
      endDate,
    });
    return res.status(201).json({
      success: true,
      message: 'Tạo mã voucher thành công',
      data: newVoucher,
    });
  } catch (e) {
    return res.status(500).json({
      success: false,
      message: e.message || 'Lỗi server khi tạo Voucher',
    });
  }
};

exports.getAllVoucher = async (req, res) => {
  try {
    const now = new Date();
    const vouchers = await Voucher.find({
      isActive: true,
      endDate: { $gte: now },
    }).sort({ createdAt: -1 });
    return res.status(200).json({
      success: true,
      message: 'Lấy danh sách voucher thành công',
      total: vouchers.length,
      data: vouchers,
    });
  } catch (e) {
    return res.status(500).json({
      success: false,
      message: e.message || 'Lỗi server khi lấy Voucher',
    });
  }
};

exports.applyVoucher = async (req, res) => {
  try {
    const { code, orderAmount } = req.body;
    if (!code) {
      return res
        .status(400)
        .json({ success: false, message: 'Vui lòng nhập mã voucher' });
    }
    const voucher = await Voucher.findOne({
      code: code.trim().toUpperCase(),
      isActive: true,
    });
    if (!voucher) {
      return res.status(404).json({
        success: false,
        message: 'Mã voucher không tồn tại hoặc đã bị vô hiệu hóa!',
      });
    }
    const now = new Date();
    if (voucher.startDate && now < voucher.startDate) {
      return res.status(400).json({
        success: false,
        message: 'Chương trình khuyến mãi chưa bắt đầu!',
      });
    }
    if (voucher.endDate && now > voucher.endDate) {
      return res.status(400).json({
        success: false,
        message: 'Mã voucher này đã hết hạn sử dụng!',
      });
    }
    if (
      voucher.usageLimit !== null &&
      voucher.usedCount >= voucher.usageLimit
    ) {
      return res.status(400).json({
        success: false,
        message: 'Mã voucher đã hết lượt sử dụng!',
      });
    }
    if (voucher.limitPerUser !== null) {
      const userUsedCount = await Order.countDocuments({
        user: req.user.id,
        voucherCode: voucher.code,
        status: { $ne: 'cancelled' },
      });

      if (userUsedCount >= voucher.limitPerUser) {
        return res.status(400).json({
          success: false,
          message: `Bạn chỉ được dùng mã này tối đa ${voucher.limitPerUser} lần!`,
        });
      }
    }

    const currentAmount = Number(orderAmount) || 0;
    if (currentAmount < voucher.minOrderAmount) {
      return res.status(400).json({
        success: false,
        message: `Đơn hàng tối thiểu phải từ ${voucher.minOrderAmount.toLocaleString('vi-VN')}đ để dùng mã này`,
      });
    }
    let discountAmount = 0;
    if (voucher.discountType === 'percent') {
      discountAmount = (currentAmount * voucher.discountValue) / 100;
      if (
        voucher.maxDiscountAmount &&
        discountAmount > voucher.maxDiscountAmount
      ) {
        discountAmount = voucher.maxDiscountAmount;
      }
    } else {
      discountAmount = voucher.discountValue;
    }
    discountAmount = Math.min(discountAmount, currentAmount);
    return res.status(200).json({
      success: true,
      message: 'Áp dụng mã giảm giá thành công!',
      data: {
        code: voucher.code,
        title: voucher.title,
        discountType: voucher.discountType,
        discountValue: voucher.discountValue,
        discountAmount: discountAmount,
        finalAmount: currentAmount - discountAmount,
      },
    });
  } catch (e) {
    return res.status(500).json({
      success: false,
      message: e.message || 'Lỗi server khi áp dụng voucher',
    });
  }
};

exports.updateVoucher = async (req, res) => {
  try {
    const voucher = await Voucher.findByIdAndUpdate(req.params.id, req.body, {
      new: true,
      runValidators: true,
    });
    if (!voucher) {
      return res.status(404).json({
        success: false,
        message: 'Không tìm thấy voucher để cập nhật',
      });
    }
    return res.status(200).json({
      success: true,
      message: 'Cập nhật voucher thành công',
      data: voucher,
    });
  } catch (e) {
    return res.status(500).json({
      success: false,
      message: e.message || 'Lỗi server khi cập nhật voucher',
    });
  }
};

exports.deleteVoucher = async (req, res) => {
  try {
    const voucher = await Voucher.findByIdAndDelete(req.params.id);
    if (!voucher) {
      return res.status(404).json({
        success: false,
        message: 'Không tìm thấy voucher để xóa',
      });
    }
    return res.status(200).json({
      success: true,
      message: 'Xóa mã voucher thành công',
    });
  } catch (e) {
    return res.status(500).json({
      success: false,
      message: e.message || 'Lỗi server khi xóa voucher',
    });
  }
};
