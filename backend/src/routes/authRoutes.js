const express = require('express');
const router = express.Router();
const authController = require('../controllers/authController');
const authMiddleware = require('../middlewares/authMiddleware');
const upload = require('../middlewares/uploadMiddleware');

router.post('/register', authController.register);
router.post('/login', authController.login);

router.get('/me', authMiddleware, authController.getMe);
router.put('/change-password', authMiddleware, authController.changePassword);

router.post('/addresses', authMiddleware, authController.addAddress);
router.put(
  '/addresses/:addressId',
  authMiddleware,
  authController.updateAddress
);
router.delete(
  '/addresses/:addressId',
  authMiddleware,
  authController.deleteAddress
);

router.put(
  '/profile',
  authMiddleware,
  upload.single('avatar'),
  authController.updateProfile
);

router.post(
  '/favorites/:foodId',
  authMiddleware,
  authController.toggleFavorite
);
router.get('/favorites', authMiddleware, authController.getFavorites);

module.exports = router;
