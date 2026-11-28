const express = require('express');
const router = express.Router();
const categoryController = require('../controllers/categoryController');
const authMiddleware = require('../middlewares/authMiddleware');
const roleMiddleware = require('../middlewares/roleMiddleware');

// Công khai cho khách hàng xem danh mục
router.get('/', categoryController.getAllCategories);
router.get('/:id', categoryController.getCategoryById);

// Chỉ Admin mới được thêm, sửa, xóa danh mục
router.post('/', authMiddleware, roleMiddleware('admin'), categoryController.createCategory);
router.put('/:id', authMiddleware, roleMiddleware('admin'), categoryController.updateCategory);
router.delete('/:id', authMiddleware, roleMiddleware('admin'), categoryController.deleteCategory);

module.exports = router;
