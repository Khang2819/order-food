const mongoose = require('mongoose');

const orderItemSchema = new mongoose.Schema({
  food: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Food',
    required: true,
  },
  name: {
    type: String,
    required: true,
  },
  image: {
    type: String,
    default: '',
  },
  price: {
    type: Number,
    required: true,
    min: 0,
  },
  quantity: {
    type: Number,
    required: true,
    min: 1,
    default: 1,
  },
  size: {
    name: { type: String, default: '' },
    price: { type: Number, default: 0 },
  },
  toppings: [
    {
      name: { type: String, required: true },
      price: { type: Number, default: 0 },
    },
  ],
});

const orderSchema = new mongoose.Schema(
  {
    // 1. Người đặt hàng
    user: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
    },

    // 2. Danh sách món đặt
    items: [orderItemSchema],

    // 3. Thông tin giao hàng
    deliveryAddress: {
      address: {
        type: String,
        required: [true, 'Vui lòng cung cấp địa chỉ nhận hàng'],
      },
      tag: {
        type: String,
        default: 'Nhà riêng',
      },
      note: {
        type: String,
        default: '',
      },
    },
    needCutlery: {
      type: Boolean,
      default: true, // Lấy dụng cụ ăn (muỗng, nĩa, đũa)
    },

    // 4. Chi tiết tiền bạc
    subtotal: {
      type: Number,
      required: true,
      min: 0,
    },
    shippingFee: {
      type: Number,
      default: 16000,
    },
    serviceFee: {
      type: Number,
      default: 0,
    },
    discountAmount: {
      type: Number,
      default: 0,
    },
    voucherCode: {
      type: String,
      default: '',
    },
    totalAmount: {
      type: Number,
      required: true,
      min: 0,
    },

    // 5. Thanh toán
    paymentMethod: {
      type: String,
      enum: ['momo', 'cash', 'zalopay', 'banking'],
      default: 'cash',
    },
    paymentStatus: {
      type: String,
      enum: ['pending', 'paid', 'failed'],
      default: 'pending',
    },

    // 6. Trạng thái tiến trình đơn
    status: {
      type: String,
      enum: ['pending', 'preparing', 'delivering', 'completed', 'cancelled'],
      default: 'pending',
    },
    cancelReason: {
      type: String,
      default: '',
    },
    isHiddenByUser: {
      type: Boolean,
      default: false,
    },
  },
  {
    timestamps: true,
  }
);

module.exports = mongoose.model('Order', orderSchema);
