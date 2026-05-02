import 'package:flutter/material.dart';
import 'shared/common_widgets.dart';

/// شاشة عرض تفاصيل الطفل
class ChildDetailsScreen extends StatelessWidget {

  // استقبال بيانات الطفل من الصفحة السابقة
  final Map<String, dynamic> child;

  const ChildDetailsScreen({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg, // لون الخلفية
      body: Directionality(
        textDirection: TextDirection.rtl, // اتجاه عربي
        child: Column(
          children: [

            /// الهيدر مع اسم الطفل
            MainHeader(
              title: child['name'], // عرض اسم الطفل في العنوان
              showBack: true,
            ),

            const SizedBox(height: 20),

            /// الكرت الرئيسي الذي يحتوي البيانات
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 10, // ظل خفيف للكرت
                  )
                ],
              ),

              child: Column(
                children: [

                  /// ===== عرض البيانات على شكل جدول =====
                  _row('اسم الطفل', child['name']),
                  _row('التاريخ', child['date'] ?? '22/3/2026'),
                  _row('المدينة', child['city'] ?? 'سيئون'),
                  _row('المستوى السابق', child['prev'] ?? 'سهل'),
                  _row('المستوى الحالي', child['level'] ?? 'متوسط'),
                  _row('نسبة التقدم', '${child['progress'] ?? 67}%'),
                  _row('النقاط المكتسبة', '${child['points'] ?? 74}'),
                  _row('الأنشطة المتدنية', child['weak'] ?? 'تمييز الأصوات'),
                  _row('التقدير العام', child['rate'] ?? 'جيد'),

                  const SizedBox(height: 16),

                  /// ===== رسم بياني بسيط (أعمدة) =====
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(7, (i) {

                      // ارتفاع كل عمود (تمثيل بيانات)
                      final heights = [20.0, 35.0, 30.0, 45.0, 40.0, 25.0, 50.0];

                      return Container(
                        width: 18,
                        height: heights[i], // تحديد ارتفاع العمود
                        decoration: BoxDecoration(
                          color: _colors[i], // لون مختلف لكل عمود
                          borderRadius: BorderRadius.circular(6),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// صف واحد من الجدول (عنوان + قيمة)
  Widget _row(String title, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade300), // خط سفلي للفصل بين الصفوف
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),

          // خط فاصل بين العنوان والقيمة
          Container(
            width: 1,
            height: 20,
            color: Colors.grey.shade300,
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.left, // محاذاة القيمة لليسار
            ),
          ),
        ],
      ),
    );
  }

  /// قائمة ألوان الأعمدة في الرسم البياني
  List<Color> get _colors => [
    Colors.orange,
    Colors.teal,
    Colors.green,
    Colors.blue,
    Colors.yellow.shade700,
    Colors.brown,
    Colors.pink,
  ];
}