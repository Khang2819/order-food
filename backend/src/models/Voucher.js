const mongoose = require('mongoose');

const voucherSchema = new mongoose.Schema(
  {
    // 1. Định danh
    code: {
      type: String,
      required: [true, 'Vui lòng nhập mã voucher'],
      unique: true,
      uppercase: true,
      trim: true,
    },
    title: {
      type: String,
      required: [true, 'Vui lòng nhập tiêu đề khuyến mãi'],
      trim: true,
    },
    description: {
      type: String,
      default: '',
    },

    discountType: {
      type: String,
      enum: ['fixed', 'percent'],
      default: 'fixed',
    },
    discountValue: {
      type: Number,
      required: [true, 'Vui lòng nhập giá trị giảm giá'],
      min: [0, 'Giá trị giảm không được âm'],
    },
    maxDiscountAmount: {
      type: Number,
      default: null, // Dùng khi giảm theo %, ví dụ giảm tối đa 50.000đ
    },

    // 3. Điều kiện đơn hàng
    minOrderAmount: {
      type: Number,
      default: 0, // Đơn tối thiểu để áp dụng mã
      min: [0, 'Giá trị đơn tối thiểu không được âm'],
    },

    // 4. Giới hạn & Thời hạn
    usageLimit: {
      type: Number,
      default: null, // null = không giới hạn số lượt
    },
    limitPerUser: {
      type: Number,
      default: 1,
    },
    usedCount: {
      type: Number,
      default: 0,
    },
    startDate: {
      type: Date,
      default: Date.now,
    },
    endDate: {
      type: Date,
      required: [true, 'Vui lòng chọn ngày hết hạn mã voucher'],
    },

    isActive: {
      type: Boolean,
      default: true,
    },
  },
  {
    timestamps: true,
  }
);

module.exports = mongoose.model('Voucher', voucherSchema);
