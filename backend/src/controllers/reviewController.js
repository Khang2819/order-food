const mongoose = require('mongoose');
const Review = require('../models/Review');
const Order = require('../models/Order');
const Food = require('../models/Food');

/**
 * Tính toán lại điểm đánh giá trung bình và tổng số lượt đánh giá cho món ăn.
 * @param {string} foodId
 */
const recalculateFoodRating = async (foodId) => {
  const stats = await Review.aggregate([
    {
      $match: {
        food: mongoose.Types.ObjectId.createFromHexString(String(foodId)),
      },
    },
    {
      $group: {
        _id: '$food',
        avgRating: { $avg: '$rating' },
        count: { $sum: 1 },
      },
    },
  ]);

  if (stats.length > 0) {
    const roundedRating = Math.round(stats[0].avgRating * 10) / 10;
    await Food.findByIdAndUpdate(foodId, {
      rating: roundedRating,
      ratingCount: String(stats[0].count),
    });
  } else {
    await Food.findByIdAndUpdate(foodId, {
      rating: 5,
      ratingCount: '0',
    });
  }
};

exports.createReview = async (req, res) => {
  try {
    const { orderId, foodId, rating, comment } = req.body;
    const userId = req.user.id;

    if (!orderId || !foodId || rating === undefined) {
      return res.status(400).json({
        success: false,
        message: 'Vui lòng cung cấp đầy đủ orderId, foodId và số sao đánh giá',
      });
    }

    const numericRating = Number(rating);
    if (Number.isNaN(numericRating) || numericRating < 1 || numericRating > 5) {
      return res.status(400).json({
        success: false,
        message: 'Số sao đánh giá phải nằm trong khoảng từ 1 đến 5',
      });
    }

    const order = await Order.findById(orderId);
    if (!order) {
      return res.status(404).json({
        success: false,
        message: 'Không tìm thấy đơn hàng',
      });
    }

    if (order.user.toString() !== userId) {
      return res.status(403).json({
        success: false,
        message: 'Bạn không có quyền đánh giá đơn hàng này',
      });
    }

    if (order.status !== 'completed') {
      return res.status(400).json({
        success: false,
        message: 'Chỉ có thể đánh giá món ăn sau khi đơn hàng đã hoàn tất',
      });
    }

    const hasFoodInOrder = order.items.some(
      (item) => item.food && item.food.toString() === String(foodId)
    );
    if (!hasFoodInOrder) {
      return res.status(400).json({
        success: false,
        message: 'Món ăn này không thuộc đơn hàng bạn đã chọn',
      });
    }

    const existingReview = await Review.findOne({
      order: orderId,
      food: foodId,
      user: userId,
    });
    if (existingReview) {
      return res.status(400).json({
        success: false,
        message: 'Bạn đã đánh giá món ăn này trong đơn hàng này rồi',
      });
    }

    const review = await Review.create({
      user: userId,
      food: foodId,
      order: orderId,
      rating: numericRating,
      comment: comment ? String(comment).trim() : '',
    });

    await recalculateFoodRating(foodId);

    const populatedReview = await Review.findById(review._id).populate(
      'user',
      'name avatar'
    );

    return res.status(201).json({
      success: true,
      message: 'Gửi đánh giá thành công',
      data: populatedReview,
    });
  } catch (error) {
    return res.status(500).json({
      success: false,
      message: error.message || 'Lỗi máy chủ khi tạo đánh giá',
    });
  }
};

exports.getReviewsByFood = async (req, res) => {
  try {
    const { foodId } = req.params;

    const reviews = await Review.find({ food: foodId })
      .populate('user', 'name avatar')
      .sort({ createdAt: -1 });

    return res.status(200).json({
      success: true,
      message: 'Lấy danh sách đánh giá thành công',
      total: reviews.length,
      data: reviews,
    });
  } catch (error) {
    return res.status(500).json({
      success: false,
      message: error.message || 'Lỗi máy chủ khi lấy danh sách đánh giá',
    });
  }
};
