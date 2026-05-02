import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart'; // لاستخدام تسجيل الخروج من Firebase
import 'shared/common_widgets.dart';

/// شاشة الإعدادات
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg, // لون الخلفية العام
      body: Directionality(
        textDirection: TextDirection.rtl, // اتجاه عربي
        child: Column(
          children: [

            /// الهيدر العلوي
            const MainHeader(
              title: 'الإعدادات',
              showBack: true,
            ),

            const SizedBox(height: 16),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [

                  /// قسم الحساب
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SectionTitle('الحساب'),
                        const SizedBox(height: 12),

                        /// الانتقال إلى صفحة الملف الشخصي
                        SettingsTile(
                          title: 'الملف الشخصي',
                          onTap: () {
                            Navigator.pushNamed(context, '/profile');
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  /// قسم حول التطبيق
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SectionTitle('حول'),
                        const SizedBox(height: 12),

                        /// الانتقال إلى صفحة "عن التطبيق"
                        SettingsTile(
                          title: 'عن التطبيق',
                          onTap: () {
                            Navigator.pushNamed(context, '/about');
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  /// قسم تسجيل الخروج
                  AppCard(
                    child: LogoutButton(
                      onTap: () => _confirmLogout(context), // عند الضغط يظهر تأكيد
                    ),
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// ================= LOGOUT =================
  /// تأكيد تسجيل الخروج قبل التنفيذ
  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('تسجيل الخروج'),
          content: const Text('هل أنت متأكد؟'),
          actions: [

            /// إلغاء العملية
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('إلغاء'),
            ),

            /// تنفيذ تسجيل الخروج
            TextButton(
              onPressed: () async {
                Navigator.pop(dialogContext);

                /// تسجيل الخروج من Firebase
                await FirebaseAuth.instance.signOut();

                /// حذف جميع الصفحات والرجوع لشاشة تسجيل الدخول
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/login',
                      (route) => false,
                );
              },
              child: const Text(
                'خروج',
                style: TextStyle(color: Colors.orange),
              ),
            ),
          ],
        );
      },
    );
  }
}