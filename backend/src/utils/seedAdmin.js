const path = require('path');
require('dotenv').config({ path: path.join(__dirname, '../../.env') });
const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');
const User = require('../models/User');
const Voucher = require('../models/Voucher');

const MONGO_URI = process.env.MONGO_URI;

async function seedAdminAndVouchers() {
  try {
    if (!MONGO_URI) {
      console.error('❌ Chưa cấu hình MONGO_URI trong file .env');
      process.exit(1);
    }

    await mongoose.connect(MONGO_URI);
    console.log('✅ Đã kết nối MongoDB!');

    // 1. Tạo tài khoản Admin (nếu chưa có)
    const adminEmail = 'admin@bepviet.vn';
    const existingAdmin = await User.findOne({ email: adminEmail });

    if (existingAdmin) {
      existingAdmin.role = 'admin';
      await existingAdmin.save();
      console.log(
        `ℹ️ Tài khoản ${adminEmail} đã tồn tại — đã đảm bảo quyền admin.`
      );
    } else {
      const hashedPassword = await bcrypt.hash('123456', 10);
      await User.create({
        name: 'Quản Trị Viên Bếp Việt',
        email: adminEmail,
        phone: '0909999999',
        password: hashedPassword,
        role: 'admin',
      });
      console.log(
        `✅ Đã tạo tài khoản Admin thành công: ${adminEmail} / 123456`
      );
    }

    // 2. Tạo thêm 2 mã Voucher mẫu (nếu chưa có)
    const sampleVouchers = [
      {
        code: 'BEPVIET20',
        title: 'Giảm 20.000đ cho đơn từ 80k',
        description: 'Áp dụng cho toàn bộ thực đơn Bếp Việt',
        discountType: 'fixed',
        discountValue: 20000,
        minOrderAmount: 80000,
        usageLimit: 200,
        limitPerUser: 2,
        endDate: new Date('2027-12-31'),
        isActive: true,
      },
      {
        code: 'FREESHIP',
        title: 'Miễn phí vận chuyển 16.000đ',
        description: 'Giảm ngay 16.000đ phí giao hàng cho đơn từ 50k',
        discountType: 'fixed',
        discountValue: 16000,
        minOrderAmount: 50000,
        usageLimit: 500,
        limitPerUser: 3,
        endDate: new Date('2027-12-31'),
        isActive: true,
      },
    ];

    for (const v of sampleVouchers) {
      const exists = await Voucher.findOne({ code: v.code });
      if (!exists) {
        await Voucher.create(v);
        console.log(`✅ Đã tạo mã voucher mẫu: ${v.code}`);
      }
    }

    process.exit(0);
  } catch (error) {
    console.error('❌ Lỗi:', error.message);
    process.exit(1);
  }
}

seedAdminAndVouchers();
