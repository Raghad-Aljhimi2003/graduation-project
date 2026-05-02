import 'package:flutter/material.dart';
import 'auth_choice_screen.dart';

/// شاشة الترحيب (قبل اختيار تسجيل الدخول أو إنشاء حساب)
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {

  bool showContent = false; // للتحكم في ظهور النصوص بشكل تدريجي

  @override
  void initState() {
    super.initState();

    /// تشغيل الأنيميشن (إظهار المحتوى بعد تأخير بسيط)
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) setState(() => showContent = true);
    });

    /// الانتقال التلقائي بعد 3 ثواني لصفحة اختيار تسجيل الدخول
    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 600), // مدة الانتقال
          pageBuilder: (_, __, ___) => const AuthChoiceScreen(),

          /// تأثير الانتقال (Fade)
          transitionsBuilder: (_, animation, __, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,

        /// خلفية بتدرج لوني
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF5FA8D3),
              Color(0xFF7FB7D9),
              Color(0xFFE7B66B),
            ],
            stops: [0.0, 0.65, 1.0], // توزيع الألوان
          ),
        ),

        child: Stack(
          children: [

            /// النصوص + اللوقو في المنتصف
            Center(
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 800),
                opacity: showContent ? 1 : 0, // إظهار تدريجي
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [

                    /// عنوان الترحيب
                    const Text(
                      'أهلاً بك',
                      style: TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),

                    const SizedBox(height: 15),

                    /// وصف التطبيق
                    const Text(
                      'تطبيق إدارة بيانات المركز ',
                      style: TextStyle(
                        fontSize: 24,
                        color: Colors.white,
                      ),
                    ),

                    const SizedBox(height: 35),

                    /// عرض اللوقو
                    Image.asset(
                      'assets/logo/logo.png',
                      width: 85,
                    ),
                  ],
                ),
              ),
            ),

            /// زخرفة مربعات (تصميم فقط)
            Positioned(
              bottom: -50,
              right: -60,
              child: Transform.rotate(
                angle: -0.3,
                child: Container(
                  width: 200,
                  height: 160,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Color(0xFF4DA3FF),
                      width: 5,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ),

            Positioned(
              bottom: -80,
              right: -80,
              child: Transform.rotate(
                angle: -0.1,
                child: Container(
                  width: 180,
                  height: 170,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Color(0xFFFFA726),
                      width: 5,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}