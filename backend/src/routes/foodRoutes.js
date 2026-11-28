const express = require('express');
const router = express.Router();
const foodController = require('../controllers/foodController');
const authMiddleware = require('../middlewares/authMiddleware');
const roleMiddleware = require('../middlewares/roleMiddleware');

// Công khai cho khách hàng xem thực đơn
router.get('/', foodController.getAllFood);
router.get('/:id', foodController.getFoodById);

// Chỉ Admin mới được thêm, sửa, xóa món ăn
router.post('/', authMiddleware, roleMiddleware('admin'), foodController.createFood);
router.put('/:id', authMiddleware, roleMiddleware('admin'), foodController.updateFood);
router.delete('/:id', authMiddleware, roleMiddleware('admin'), foodController.deleteFood);

module.exports = router;
