import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/storage/token_storage.dart';
import '../../auth/presentation/login_screen.dart';
import '../../auth/presentation/register_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  // Dữ liệu Onboarding (khớp mẫu thiết kế)
  final List<Map<String, dynamic>> _pages = [
    {
      'image':
          'https://images.unsplash.com/photo-1582878826629-29b7ad1cdc43?w=800',
      'tagTop': '🔥 Vị truyền thống',
      'tagBottom': '🔴 Đang sôi 100°C',
      'title': 'Món ngon nóng hổi giao tận\ncửa trong 20 phút ⚡',
      'description':
          'Hơn 5.000 quán ăn và nhà hàng tuyển chọn tại TP.HCM sẵn sàng phục vụ bữa ăn nóng sốt mỗi ngày.',
      'badges': [
        {'icon': Icons.bolt_rounded, 'text': 'Giao siêu tốc 20p'},
        {'icon': Icons.inventory_2_outlined, 'text': 'Đóng gói cách nhiệt'},
        {'icon': Icons.soup_kitchen_rounded, 'text': '100% tươi nóng'},
      ],
    },
    {
      'image':
          'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=800',
      'tagTop': '⭐ Bán chạy số 1',
      'tagBottom': '🛵 Miễn phí giao hàng',
      'title': 'Đa dạng thực đơn chuẩn vị\ntừ quán quen đến nhà hàng 🍱',
      'description':
          'Cơm tấm, phở bò, trà sữa hay món ăn vặt yêu thích đều có mặt ngay trong tầm tay bạn.',
      'badges': [
        {'icon': Icons.restaurant_rounded, 'text': 'Chuẩn vị gia truyền'},
        {'icon': Icons.verified_outlined, 'text': 'Vệ sinh an toàn'},
        {'icon': Icons.local_offer_outlined, 'text': 'Ưu đãi mỗi ngày'},
      ],
    },
    {
      'image':
          'https://images.unsplash.com/photo-1558857563-b37cf528c1d5?w=800',
      'tagTop': '🎁 Voucher 30%',
      'tagBottom': '⚡ Đặt món liền tay',
      'title': 'Ưu đãi ngập tràn cho\nbữa trưa và bữa tối 🎉',
      'description':
          'Hàng ngàn mã giảm giá và freeship đang chờ đón bạn. Đăng ký ngay hôm nay!',
      'badges': [
        {'icon': Icons.percent_rounded, 'text': 'Giảm đến 50%'},
        {'icon': Icons.card_giftcard_rounded, 'text': 'Tích điểm đổi quà'},
        {'icon': Icons.support_agent_rounded, 'text': 'Hỗ trợ 24/7'},
      ],
    },
  ];

  Future<void> _completeOnboarding({bool toRegister = false}) async {
    // Đánh dấu đã xem Onboarding để lần sau mở app không hiện lại nữa
    await TokenStorage.setHasSeenOnboarding();
    if (!mounted) return;

    if (toRegister) {
      // Đặt LoginScreen làm màn hình chính, rồi mở RegisterScreen lên trên
      // Nhờ vậy khi người dùng bấm nút Back (<) ở màn đăng ký sẽ quay về Đăng nhập chuẩn xác, không bị màn hình đen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const RegisterScreen()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Nút Bỏ qua góc phải
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  onTap: () => _completeOnboarding(toRegister: false),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Bỏ qua',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSub,
                        ),
                      ),
                      SizedBox(width: 2),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: AppColors.textSub,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),

            // PageView nội dung
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _pages.length,
                onPageChanged: (index) {
                  setState(() => _currentIndex = index);
                },
                itemBuilder: (context, index) {
                  final item = _pages[index];
                  final List badges = item['badges'];

                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const SizedBox(height: 10),
                        // 1. Ảnh món ăn kèm 2 Tag nổi bật
                        Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(24),
                              child: Container(
                                width: double.infinity,
                                height: 260,
                                color: AppColors.primaryLight,
                                child: Image.network(
                                  item['image'],
                                  fit: BoxFit.cover,
                                  errorBuilder:
                                      (_, __, ___) => const Center(
                                        child: Icon(
                                          Icons.fastfood_rounded,
                                          size: 80,
                                          color: AppColors.primaryRust,
                                        ),
                                      ),
                                ),
                              ),
                            ),
                            Positioned(
                              top: 14,
                              right: 14,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.95),
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x15000000),
                                      blurRadius: 6,
                                      offset: Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Text(
                                  item['tagTop'],
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textMain,
                                  ),
                                ),
                              ),
                            ),
                            // Tag dưới trái (🔴 Đang sôi 100°C)
                            Positioned(
                              bottom: 14,
                              left: 14,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.95),
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x15000000),
                                      blurRadius: 6,
                                      offset: Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Text(
                                  item['tagBottom'],
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textMain,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // 2. Tiêu đề lớn
                        Text(
                          item['title'],
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textMain,
                            height: 1.25,
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(height: 12),

                        // 3. Đoạn mô tả
                        Text(
                          item['description'],
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 13.5,
                            color: AppColors.textSub,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 18),

                        // 4. Chỉ số chấm trang (Dots Indicator)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(_pages.length, (dotIndex) {
                            final isActive = dotIndex == _currentIndex;
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              width: isActive ? 24 : 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color:
                                    isActive
                                        ? AppColors.primaryRust
                                        : Colors.grey.shade300,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            );
                          }),
                        ),
                        const SizedBox(height: 20),

                        // 5. Ba huy hiệu đặc trưng (Badges)
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.center,
                          children:
                              badges.map((b) {
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF7F7F8),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: Colors.grey.shade200,
                                      width: 1,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        b['icon'] as IconData,
                                        size: 15,
                                        color: AppColors.primaryRust,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        b['text'] as String,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textMain,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  );
                },
              ),
            ),

            // 6. Nút BẮT ĐẦU NGAY
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryRust,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26),
                    ),
                  ),
                  onPressed: () {
                    if (_currentIndex < _pages.length - 1) {
                      _pageController.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    } else {
                      _completeOnboarding(toRegister: true);
                    }
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _currentIndex == _pages.length - 1
                            ? 'BẮT ĐẦU NGAY'
                            : 'TIẾP TỤC',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // 7. Dòng: Bạn đã có tài khoản? Đăng nhập ngay
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Bạn đã có tài khoản? ',
                    style: TextStyle(fontSize: 13, color: AppColors.textSub),
                  ),
                  GestureDetector(
                    onTap: () => _completeOnboarding(toRegister: false),
                    child: const Text(
                      'Đăng nhập ngay',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryRust,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
