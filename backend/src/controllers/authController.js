const User = require('../models/User');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');

//đăng kí

exports.register = async (req, res) => {
  try {
    const { name, email, password, phone } = req.body;

    if (!name || !email || !password || !phone) {
      return res
        .status(400)
        .json({ message: 'Vui lòng điền đầy đủ tất cả các trường' });
    }

    const existingUser = await User.findOne({ email });
    if (existingUser) {
      return res.status(400).json({ message: 'Email này đã được sử dùng rồi' });
    }

    const hashedPassword = await bcrypt.hash(password, 10);

    const newUser = new User({
      name,
      email,
      password: hashedPassword,
      phone,
    });
    await newUser.save();
    res.status(201).json({
      message: 'Bạn đã đăng kí tài khoản thành công',
      user: {
        id: newUser._id,
        name: newUser.name,
        email: newUser.email,
        phone: newUser.phone,
        role: newUser.role,
      },
    });
  } catch (e) {
    res.status(500).json({ message: 'Lỗi server: ' + e.message });
  }
};

//đăng nhập

exports.login = async (req, res) => {
  try {
    const { email, password } = req.body;

    if (!email || !password) {
      return res
        .status(400)
        .json({ message: 'Vui lòng nhập đầy đủ tài khoản và mật khẩu' });
    }

    const account = email.trim();
    const user = await User.findOne({
      $or: [{ email: account.toLowerCase() }, { phone: account }],
    });
    if (!user) {
      return res.status(400).json({ message: 'Sai tài khoản hoặc mật khẩu' });
    }
    const isMatch = await bcrypt.compare(password, user.password);
    if (!isMatch) {
      return res.status(400).json({ message: 'Sai tài khoản hoặc mật khẩu' });
    }
    const token = jwt.sign(
      { id: user._id, role: user.role },
      process.env.JWT_SECRET,
      { expiresIn: '3d' }
    );
    res.json({
      message: 'Đăng nhập thành công!',
      token: token,
      user: {
        id: user._id,
        name: user.name,
        email: user.email,
        phone: user.phone,
        role: user.role,
      },
    });
  } catch (e) {
    res.status(500).json({ message: 'Lỗi server: ' + e.message });
  }
};

exports.getMe = async (req, res) => {
  try {
    const user = await User.findById(req.user.id).select('-password');
    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'Không tìm thấy thông tin người dùng',
      });
    }
    return res.status(200).json({
      success: true,
      message: 'Lấy thông tin cá nhân thành công',
      data: user,
    });
  } catch (e) {
    return res.status(500).json({
      success: false,
      message: e.message || 'Lỗi server khi lấy thông tin cá nhân',
    });
  }
};

exports.updateProfile = async (req, res) => {
  try {
    const { name, phone, avatar } = req.body || {};
    const updateData = {};

    if (name !== undefined) updateData.name = name.trim();
    if (phone !== undefined) updateData.phone = phone.trim();
    if (avatar !== undefined) updateData.avatar = avatar;

    if (req.file) {
      updateData.avatar = req.file.path;
    }

    const updatedUser = await User.findByIdAndUpdate(req.user.id, updateData, {
      new: true,
      runValidators: true,
    }).select('-password');

    if (!updatedUser) {
      return res.status(404).json({
        success: false,
        message: 'Không tìm thấy người dùng',
      });
    }

    return res.status(200).json({
      success: true,
      message: 'Cập nhật hồ sơ thành công',
      data: updatedUser,
    });
  } catch (e) {
    return res.status(500).json({
      success: false,
      message: e.message || 'Lỗi server khi cập nhật hồ sơ',
    });
  }
};

exports.changePassword = async (req, res) => {
  try {
    const { currentPassword, newPassword } = req.body;

    if (!currentPassword || !newPassword) {
      return res.status(400).json({
        success: false,
        message: 'Vui lòng nhập đầy đủ mật khẩu hiện tại và mật khẩu mới',
      });
    }
    if (newPassword.length < 6) {
      return res.status(400).json({
        success: false,
        message: 'Mật khẩu mới phải có ít nhất 6 ký tự',
      });
    }

    const user = await User.findById(req.user.id);
    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'Không tìm thấy người dùng',
      });
    }

    const isMatch = await bcrypt.compare(currentPassword, user.password);
    if (!isMatch) {
      return res.status(400).json({
        success: false,
        message: 'Mật khẩu hiện tại không chính xác',
      });
    }

    user.password = await bcrypt.hash(newPassword, 10);
    await user.save();

    return res.status(200).json({
      success: true,
      message: 'Đổi mật khẩu thành công',
    });
  } catch (e) {
    return res.status(500).json({
      success: false,
      message: e.message || 'Lỗi server khi đổi mật khẩu',
    });
  }
};

// Thêm địa chỉ nhận hàng mới (POST /api/auth/addresses)
exports.addAddress = async (req, res) => {
  try {
    const { title, address, note, isDefault } = req.body;

    if (!address || !address.trim()) {
      return res.status(400).json({
        success: false,
        message: 'Vui lòng nhập địa chỉ giao hàng',
      });
    }

    const user = await User.findById(req.user.id);
    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'Không tìm thấy người dùng',
      });
    }

    // Nếu là địa chỉ đầu tiên hoặc được chọn làm mặc định -> bỏ mặc định các địa chỉ cũ
    const shouldBeDefault = Boolean(isDefault) || user.addresses.length === 0;
    if (shouldBeDefault) {
      user.addresses.forEach((addr) => {
        addr.isDefault = false;
      });
    }

    user.addresses.push({
      title: title?.trim() || 'Nhà riêng',
      address: address.trim(),
      note: note?.trim() || '',
      isDefault: shouldBeDefault,
    });

    await user.save();

    return res.status(201).json({
      success: true,
      message: 'Thêm địa chỉ giao hàng thành công',
      data: user.addresses,
    });
  } catch (e) {
    return res.status(500).json({
      success: false,
      message: e.message || 'Lỗi server khi thêm địa chỉ',
    });
  }
};

exports.updateAddress = async (req, res) => {
  try {
    const { title, address, note, isDefault } = req.body;
    const user = await User.findById(req.user.id);
    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'Không tìm thấy người dùng',
      });
    }

    const targetAddr = user.addresses.id(req.params.addressId);
    if (!targetAddr) {
      return res.status(404).json({
        success: false,
        message: 'Không tìm thấy địa chỉ này',
      });
    }

    if (isDefault === true) {
      user.addresses.forEach((addr) => {
        addr.isDefault = false;
      });
    }

    if (title !== undefined) targetAddr.title = title.trim();
    if (address !== undefined) targetAddr.address = address.trim();
    if (note !== undefined) targetAddr.note = note.trim();
    if (isDefault !== undefined) targetAddr.isDefault = Boolean(isDefault);

    await user.save();

    return res.status(200).json({
      success: true,
      message: 'Cập nhật địa chỉ thành công',
      data: user.addresses,
    });
  } catch (e) {
    return res.status(500).json({
      success: false,
      message: e.message || 'Lỗi server khi cập nhật địa chỉ',
    });
  }
};

exports.deleteAddress = async (req, res) => {
  try {
    const user = await User.findById(req.user.id);
    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'Không tìm thấy người dùng',
      });
    }

    const targetAddr = user.addresses.id(req.params.addressId);
    if (!targetAddr) {
      return res.status(404).json({
        success: false,
        message: 'Không tìm thấy địa chỉ cần xóa',
      });
    }

    const wasDefault = targetAddr.isDefault;
    user.addresses.pull(req.params.addressId);

    if (wasDefault && user.addresses.length > 0) {
      user.addresses[0].isDefault = true;
    }

    await user.save();

    return res.status(200).json({
      success: true,
      message: 'Xóa địa chỉ thành công',
      data: user.addresses,
    });
  } catch (e) {
    return res.status(500).json({
      success: false,
      message: e.message || 'Lỗi server khi xóa địa chỉ',
    });
  }
};

exports.toggleFavorite = async (req, res) => {
  try {
    const { foodId } = req.params;
    const user = await User.findById(req.user.id);
    const isExisted = user.favorites.some((id) => id.toString() === foodId);
    if (isExisted) {
      user.favorites.pull(foodId);
    } else {
      user.favorites.push(foodId);
    }
    await user.save();

    return res.status(200).json({
      success: true,
      isFavorite: !isExisted,
      message: isExisted
        ? 'Đã bỏ khỏi danh sách yêu thích'
        : 'Đã thêm vào danh sách yêu thích',
      data: user.favorites,
    });
  } catch (e) {
    return res.status(500).json({
      success: false,
      message: e.message || 'Lỗi server khi ấn thích',
    });
  }
};

exports.getFavorites = async (req, res) => {
  try {
    const user = await User.findById(req.user.id).populate('favorites');
    return res.status(200).json({
      success: true,
      message: 'Lấy danh sách món yêu thích thành công',
      total: user.favorites.length,
      data: user.favorites,
    });
  } catch (e) {
    return res.status(500).json({
      success: false,
      message: e.message || 'Lỗi server khi lấy danh sách yêu thích',
    });
  }
};
