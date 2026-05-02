import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// شاشة البداية (Splash)
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {

  /// قيم التحكم في ظهور الصور (الشفافية)
  double firstOpacity = 0;
  double secondOpacity = 0;
  double thirdOpacity = 0;

  @override
  void initState() {
    super.initState();
    _startAnimation(); // بدء الأنيميشن عند فتح الشاشة
  }

  /// ================= ANIMATION =================
  /// تشغيل الأنيميشن بشكل متدرج ثم الانتقال حسب حالة تسجيل الدخول
  void _startAnimation() async {

    /// إظهار الصورة الأولى
    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    setState(() => firstOpacity = 1);

    /// إظهار الصورة الثانية
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    setState(() => secondOpacity = 1);

    /// إظهار الصورة الثالثة
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    setState(() => thirdOpacity = 1);

    /// انتظار بسيط بعد انتهاء الأنيميشن
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;

    /// ================= AUTH CHECK =================
    /// التحقق هل المستخدم مسجل دخول أو لا
    final user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      /// إذا مسجل دخول → الانتقال للصفحة الرئيسية
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      /// إذا غير مسجل → الانتقال لصفحة البداية (Welcome)
      Navigator.pushReplacementNamed(context, '/welcome');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFDF5), // لون الخلفية
      body: Stack(
        children: [

          /// الصورة اليسار (تظهر أولاً)
          Align(
            alignment: Alignment.centerLeft,
            child: AnimatedOpacity(
              opacity: firstOpacity, // التحكم في الظهور
              duration: const Duration(milliseconds: 600),
              child: Image.asset('assets/images/first.png'),
            ),
          ),

          /// الصورة الوسط (تظهر بعد الأولى)
          Align(
            alignment: Alignment.center,
            child: AnimatedOpacity(
              opacity: secondOpacity,
              duration: const Duration(milliseconds: 600),
              child: Image.asset('assets/images/second.png'),
            ),
          ),

          /// الصورة اليمين (تظهر أخيراً)
          Align(
            alignment: Alignment.centerRight,
            child: AnimatedOpacity(
              opacity: thirdOpacity,
              duration: const Duration(milliseconds: 600),
              child: Image.asset('assets/images/third.png'),
            ),
          ),
        ],
      ),
    );
  }
}