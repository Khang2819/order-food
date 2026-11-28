const express = require('express');
const router = express.Router();
const voucherController = require('../controllers/voucherController');
const authMiddleware = require('../middlewares/authMiddleware');
const roleMiddleware = require('../middlewares/roleMiddleware');

router.get('/', voucherController.getAllVoucher);

router.post('/apply', authMiddleware, voucherController.applyVoucher);

router.post(
  '/',
  authMiddleware,
  roleMiddleware('admin'),
  voucherController.createVoucher
);
router.put(
  '/:id',
  authMiddleware,
  roleMiddleware('admin'),
  voucherController.updateVoucher
);
router.delete(
  '/:id',
  authMiddleware,
  roleMiddleware('admin'),
  voucherController.deleteVoucher
);

module.exports = router;
