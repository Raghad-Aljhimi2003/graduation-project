import 'package:flutter/material.dart';
import 'shared/common_widgets.dart';

/// شاشة اختيار تسجيل الدخول أو إنشاء حساب
class AuthChoiceScreen extends StatelessWidget {
  const AuthChoiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg, // لون الخلفية
      body: Directionality(
        textDirection: TextDirection.rtl, // اتجاه الواجهة من اليمين لليسار
        child: Stack(
          children: [

            /// خلفية الصفحة
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(color: AppColors.bg),
              ),
            ),

            /// عناصر الزخرفة العلوية
            Positioned(
              top: 30,
              left: -60,
              child: Image.asset(
                'assets/decor/top_blue_border.png',
                width: 200,
              ),
            ),
            Positioned(
              top: -20,
              left: -20,
              child: Image.asset(
                'assets/decor/top_orange_border.png',
                width: 220,
              ),
            ),
            Positioned(
              top: 60,
              left: -40,
              child: Image.asset(
                'assets/decor/top_blue_fill.png',
                width: 130,
              ),
            ),

            /// عناصر الزخرفة السفلية
            Positioned(
              bottom: -90,
              right: -80,
              child: Image.asset(
                'assets/decor/bottom_blue_border.png',
                width: 200,
              ),
            ),
            Positioned(
              bottom: -90,
              right: -75,
              child: Image.asset(
                'assets/decor/bottom_orange_border.png',
                width: 240,
              ),
            ),
            Positioned(
              bottom: -15,
              right: -20,
              child: Image.asset(
                'assets/decor/bottom_blue_fill.png',
                width: 120,
              ),
            ),

            /// المحتوى الرئيسي
            SafeArea(
              // لضمان عدم تداخل العناصر مع شريط النظام
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min, // تقليل ارتفاع العمود حسب المحتوى
                  children: [

                    /// زر تسجيل الدخول
                    MainButton(
                      text: 'تسجيل الدخول',
                      color: AppColors.primary,
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          '/login',
                          arguments: true, // إرسال قيمة لمعرفة نوع الدخول
                        );
                      },
                    ),

                    const SizedBox(height: 20), // مسافة بين الأزرار

                    /// زر إنشاء حساب جديد
                    MainButton(
                      text: 'إنشاء حساب جديد',
                      color: const Color(0xFF2F86FF),
                      onTap: () {
                        Navigator.pushNamed(context, '/register'); // الانتقال لصفحة التسجيل
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}