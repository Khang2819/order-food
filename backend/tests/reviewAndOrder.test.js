const test = require('node:test');
const assert = require('node:assert/strict');

const reviewController = require('../src/controllers/reviewController');
const foodController = require('../src/controllers/foodController');
const Order = require('../src/models/Order');
const Review = require('../src/models/Review');
const Food = require('../src/models/Food');

const createMockRes = () => {
  const res = {
    statusCode: 200,
    body: null,
    status(code) {
      this.statusCode = code;
      return this;
    },
    json(payload) {
      this.body = payload;
      return this;
    },
  };
  return res;
};

test('createReview trả về 400 nếu thiếu orderId, foodId hoặc rating', async () => {
  const req = { user: { id: 'u1' }, body: { orderId: 'o1' } };
  const res = createMockRes();

  await reviewController.createReview(req, res);

  assert.equal(res.statusCode, 400);
  assert.equal(res.body.success, false);
});

test('createReview trả về 400 nếu rating ngoài khoảng 1..5', async () => {
  const req = {
    user: { id: 'u1' },
    body: { orderId: 'o1', foodId: 'f1', rating: 6 },
  };
  const res = createMockRes();

  await reviewController.createReview(req, res);

  assert.equal(res.statusCode, 400);
  assert.equal(res.body.success, false);
});

test('createReview trả về 400 nếu đơn hàng chưa hoàn tất (status !== completed)', async () => {
  const originalFindById = Order.findById;
  Order.findById = async () => ({
    _id: 'o1',
    user: 'u1',
    status: 'delivering',
    items: [{ food: 'f1' }],
  });

  try {
    const req = {
      user: { id: 'u1' },
      body: { orderId: 'o1', foodId: 'f1', rating: 5, comment: 'Ngon' },
    };
    const res = createMockRes();

    await reviewController.createReview(req, res);

    assert.equal(res.statusCode, 400);
    assert.equal(res.body.success, false);
  } finally {
    Order.findById = originalFindById;
  }
});

test('createReview trả về 400 nếu món ăn đã được đánh giá trong đơn hàng', async () => {
  const originalOrderFind = Order.findById;
  const originalReviewFindOne = Review.findOne;

  Order.findById = async () => ({
    _id: 'o1',
    user: 'u1',
    status: 'completed',
    items: [{ food: 'f1' }],
  });
  Review.findOne = async () => ({ _id: 'r1' });

  try {
    const req = {
      user: { id: 'u1' },
      body: { orderId: 'o1', foodId: 'f1', rating: 5 },
    };
    const res = createMockRes();

    await reviewController.createReview(req, res);

    assert.equal(res.statusCode, 400);
    assert.equal(res.body.success, false);
  } finally {
    Order.findById = originalOrderFind;
    Review.findOne = originalReviewFindOne;
  }
});

test('getAllFood lọc isAvailable: true mặc định và bỏ lọc khi includeUnavailable=true', async () => {
  const capturedQueries = [];
  const originalFind = Food.find;
  const originalCount = Food.countDocuments;

  Food.find = (query) => {
    capturedQueries.push(query);
    return {
      populate: () => ({
        sort: () => ({
          skip: () => ({
            limit: async () => [],
          }),
        }),
      }),
    };
  };
  Food.countDocuments = async () => 0;

  try {
    await foodController.getAllFood({ query: {} }, createMockRes());
    await foodController.getAllFood(
      { query: { includeUnavailable: 'true' } },
      createMockRes()
    );

    assert.equal(capturedQueries[0].isAvailable, true);
    assert.equal('isAvailable' in capturedQueries[1], false);
  } finally {
    Food.find = originalFind;
    Food.countDocuments = originalCount;
  }
});
