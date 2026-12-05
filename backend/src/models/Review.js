const mongoose = require('mongoose');

const reviewSchema = new mongoose.Schema(
  {
    user: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
    },

    food: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Food',
      required: true,
    },

    order: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Order',
      required: true,
    },

    rating: {
      type: Number,
      required: [true, 'Vui lòng chọn số sao đánh giá'],
      min: [1, 'Đánh giá tối thiểu là 1 sao'],
      max: [5, 'Đánh giá tối đa là 5 sao'],
    },

    comment: {
      type: String,
      default: '',
      trim: true,
      maxlength: [500, 'Bình luận tối đa 500 ký tự'],
    },
  },
  {
    timestamps: true,
  }
);

reviewSchema.index({ order: 1, food: 1, user: 1 }, { unique: true });

module.exports = mongoose.model('Review', reviewSchema);
