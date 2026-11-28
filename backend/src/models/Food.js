const mongoose = require('mongoose');

const foodSchema = new mongoose.Schema(
  {
    name: {
      type: String,
      required: [true, 'Vui lòng nhập tên món ăn'],
    },
    restaurantName: {
      type: String,
      default: 'Quán ngon chuẩn vị',
    },
    price: {
      type: Number,
      required: [true, 'Vui lòng nhập giá món ăn'],
      min: 0,
    },
    image: {
      type: String,
      required: [true, 'Vui lòng cung cấp link ảnh món ăn'],
    },
    description: {
      type: String,
      default: '',
    },
    tag: {
      type: String,
      default: 'Món Bán Chạy Nhất',
    },
    rating: {
      type: Number,
      default: 4.9,
    },
    ratingCount: {
      type: String,
      default: '1k+',
    },
    deliveryTime: {
      type: String,
      default: '15–20 phút',
    },
    calories: {
      type: String,
      default: '550 kcal',
    },
    secretTip: {
      type: String,
      default: 'Chế biến tươi mới mỗi ngày, gia vị đậm đà thơm ngon.',
    },
    soldCount: {
      type: String,
      default: '1k+ đã mua',
    },

    category: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Category',
      required: true,
    },
    size: [
      {
        name: { type: String, required: true },
        description: { type: String, default: '' },
        price: { type: Number, default: 0 },
      },
    ],
    topings: [
      {
        name: { type: String, required: true },
        description: { type: String, default: '' },
        price: { type: Number, default: 0 },
      },
    ],
    isAvailable: {
      type: Boolean,
      default: true,
    },
  },
  { timestamps: true }
);

module.exports = mongoose.model('Food', foodSchema);
