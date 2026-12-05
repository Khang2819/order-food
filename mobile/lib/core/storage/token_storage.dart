import 'package:shared_preferences/shared_preferences.dart';

class TokenStorage {
  static const String _tokenKey = 'auth_token';
  static const String _userNameKey = 'auth_user_name';
  static const String _userRoleKey = 'auth_user_role';
  static const String _hasSeenOnboardingKey = 'has_seen_onboarding';

  // Lưu trạng thái đã xem Onboarding
  static Future<void> setHasSeenOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_hasSeenOnboardingKey, true);
  }

  // Kiểm tra đã xem Onboarding chưa (mặc định false)
  static Future<bool> hasSeenOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_hasSeenOnboardingKey) ?? false;
  }

  // Lưu token, tên và quyền (role) người dùng vào máy
  static Future<void> saveToken(
    String token, {
    String? userName,
    String? userRole,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    if (userName != null) {
      await prefs.setString(_userNameKey, userName);
    }
    if (userRole != null) {
      await prefs.setString(_userRoleKey, userRole);
    }
  }

  // Lấy token từ máy
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  // Lấy tên người dùng đã lưu
  static Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userNameKey);
  }

  // Lấy quyền (user / admin) đã lưu
  static Future<String?> getUserRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userRoleKey);
  }

  // Xóa token (khi đăng xuất)
  static Future<void> removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userNameKey);
    await prefs.remove(_userRoleKey);
  }
}
