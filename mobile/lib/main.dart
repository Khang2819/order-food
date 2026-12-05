import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/storage/token_storage.dart';
import 'features/admin/presentation/admin_shell_screen.dart';
import 'features/auth/cubit/auth_cubit.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/cart/cubit/cart_cubit.dart';
import 'features/main_shell/presentation/main_shell_screen.dart';
import 'features/onboarding/presentation/onboarding_screen.dart';
import 'features/profile/cubit/profile_cubit.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  // 1. Kiểm tra trạng thái đăng nhập & quyền (user / admin)
  final token = await TokenStorage.getToken();
  final bool isLoggedIn = token != null && token.isNotEmpty;
  final userRole = await TokenStorage.getUserRole();
  final bool isAdmin = userRole?.toLowerCase() == 'admin';

  // 2. Kiểm tra xem người dùng đã từng xem Onboarding chưa
  final bool hasSeenOnboarding = await TokenStorage.hasSeenOnboarding();

  runApp(
    MyApp(
      isLoggedIn: isLoggedIn,
      isAdmin: isAdmin,
      hasSeenOnboarding: hasSeenOnboarding,
    ),
  );
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;
  final bool isAdmin;
  final bool hasSeenOnboarding;

  const MyApp({
    super.key,
    this.isLoggedIn = false,
    this.isAdmin = false,
    this.hasSeenOnboarding = false,
  });

  @override
  Widget build(BuildContext context) {
    // Luồng điều hướng khởi động:
    // 1. Đã đăng nhập -> Vào AdminShellScreen (nếu admin) hoặc MainShellScreen (nếu user)
    // 2. Chưa đăng nhập & là người mới chưa xem Onboarding -> Vào OnboardingScreen
    // 3. Chưa đăng nhập nhưng đã từng xem Onboarding rồi -> Vào LoginScreen
    Widget initialScreen;
    if (isLoggedIn) {
      initialScreen =
          isAdmin ? const AdminShellScreen() : const MainShellScreen();
    } else if (!hasSeenOnboarding) {
      initialScreen = const OnboardingScreen();
    } else {
      initialScreen = const LoginScreen();
    }

    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>(create: (context) => AuthCubit()),
        BlocProvider<CartCubit>(create: (context) => CartCubit()),
        BlocProvider<ProfileCubit>(
          create: (context) => ProfileCubit()..loadProfile(),
        ),
      ],
      child: MaterialApp(
        title: 'FoodHub Sài Gòn',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFFFCFCFD),
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFFEA580C),
            primary: const Color(0xFFEA580C),
          ),
        ),
        home: initialScreen,
      ),
    );
  }
}
