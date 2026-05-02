import 'package:flutter/material.dart';
import 'shared/common_widgets.dart';

/// شاشة "حول التطبيق"
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg, // تحديد لون الخلفية العام
      body: Directionality(
        textDirection: TextDirection.rtl, // جعل اتجاه الصفحة من اليمين لليسار
        child: Column(
          children: [

            /// الهيدر العلوي مع زر الرجوع
            const MainHeader(
              title: 'حول التطبيق',
              showBack: true,
            ),

            const SizedBox(height: 16), // مسافة بين الهيدر والمحتوى

            Expanded(
              // لتعبئة باقي المساحة بالمحتوى القابل للتمرير
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [

                  /// كارد يحتوي على وصف التطبيق والإصدار
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: const [

                        /// عنوان القسم
                        SectionTitle('عن التطبيق'),
                        SizedBox(height: 12),

                        /// وصف مختصر للتطبيق
                        Text(
                          'هذا التطبيق يساعد ولي الأمر على متابعة الطفل ومراقبة الأنشطة بسهولة.',
                        ),

                        SizedBox(height: 16),

                        /// قسم معلومات الإصدار
                        SectionTitle('الإصدار'),
                        SizedBox(height: 10),

                        /// عرض رقم الإصدار
                        InfoRow(title: 'Version', value: '1.0.0'),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14), // مسافة بين الكروت

                  /// كارد يحتوي على معلومات إضافية
                  AppCard(
                    child: Column(
                      children: const [

                        /// عنوان القسم
                        SectionTitle('معلومات'),
                        SizedBox(height: 10),

                        /// عرض اسم المطور
                        InfoRow(title: 'المطور', value: 'مشروع تخرج'),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24), // مسافة سفلية
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}