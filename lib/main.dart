import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

// ===== الشاشات =====
import 'screens/splash_screen.dart';
import 'screens/welcome_screen.dart';
import 'screens/auth_choice_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/center_info_screen.dart';
import 'screens/home_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/about_screen.dart';
import 'screens/children_screen.dart';
import 'screens/reports_screen.dart';
import 'screens/child_details_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: '/splash',

      routes: {

        /// البداية
        '/splash': (context) => const SplashScreen(),

        /// اختيار تلقائي (مهم)
        '/welcome': (context) => const WelcomeScreen(),
        '/auth': (context) => const AuthChoiceScreen(),

        /// تسجيل
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),

        /// بيانات المركز
        '/centerInfo': (context) => const CenterInfoScreen(),

        /// الهوم (🔥 تم التعديل هنا)
        '/home': (context) => const HomeScreen(),

        /// الأطفال + التقارير
        '/children': (context) => const ChildrenScreen(),
        '/report': (context) => const ReportsScreen(),

        '/childDetails': (context) {
          final data = ModalRoute.of(context)!.settings.arguments;
          return ChildDetailsScreen(
            child: data as Map<String, dynamic>,
          );
        },

        /// الإعدادات
        '/settings': (context) => const SettingsScreen(),

        /// البروفايل
        '/profile': (context) => const ProfileScreen(),

        /// حول
        '/about': (context) => const AboutScreen(),
      },
    );
  }
}