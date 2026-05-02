import 'package:flutter/material.dart';
import 'shared/common_widgets.dart';

/// شاشة عرض التقارير والبيانات العامة
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {

  /// Controller لحقل البحث
  final TextEditingController searchController = TextEditingController();

  /// جميع البيانات (الأصلية)
  List<Map<String, dynamic>> allData = [];

  /// البيانات بعد التصفية (نتائج البحث)
  List<Map<String, dynamic>> filtered = [];

  bool isLoading = true; // حالة التحميل

  @override
  void initState() {
    super.initState();
    loadData(); // تحميل البيانات عند فتح الصفحة
  }

  /// ================= LOAD DATA =================
  /// جلب البيانات (حالياً تجريبية ويمكن ربطها مع Firebase)
  Future<void> loadData() async {

    await Future.delayed(const Duration(seconds: 1)); // محاكاة تحميل

    /// مستقبلاً يتم استبدالها ببيانات من Firebase
    // final data = await FirebaseService.getChildren();

    final data = [
      {'name': 'محمد', 'level': 'متوسط', 'city': 'سيئون'},
      {'name': 'سارة', 'level': 'متوسط', 'city': 'تريم'},
    ];

    setState(() {
      allData = data; // تخزين البيانات الأصلية
      filtered = data; // عرضها مباشرة
      isLoading = false; // إيقاف التحميل
    });
  }

  /// ================= SEARCH =================
  /// البحث داخل البيانات (بالاسم أو المدينة)
  void search(String value) {
    setState(() {
      filtered = allData.where((e) {
        return e['name'].toString().contains(value) ||
            e['city'].toString().contains(value);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Directionality(
        textDirection: TextDirection.rtl, // اتجاه عربي
        child: Stack(
          children: [

            Column(
              children: [

                /// الهيدر (يعرض اسم المركز إذا موجود)
                MainHeader(
                  title: AppState.centerName.isEmpty
                      ? 'البيانات العامة'
                      : AppState.centerName,
                ),

                const SizedBox(height: 10),

                /// حقل البحث
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: TextField(
                    controller: searchController,
                    onChanged: search, // تنفيذ البحث عند الكتابة
                    decoration: InputDecoration(
                      hintText: 'بحث...',
                      filled: true,
                      fillColor: Colors.white,
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                /// عرض الحالات الثلاث:
                /// 1- تحميل
                /// 2- لا توجد بيانات
                /// 3- عرض القائمة
                Expanded(
                  child: isLoading
                      ? const Center(
                    child: CircularProgressIndicator(),
                  )
                      : filtered.isEmpty
                      ? const Center(
                    child: Text('لا توجد بيانات'),
                  )
                      : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filtered.length,
                    itemBuilder: (context, i) {
                      return _card(filtered[i]); // عرض كل عنصر
                    },
                  ),
                ),

                const SizedBox(height: 90),
              ],
            ),

            /// شريط التنقل السفلي
            Positioned(
              bottom: 20,
              left: 0,
              right: 0,
              child: AppBottomNav(
                currentIndex: 1, // الصفحة الحالية
                onTap: (index) {
                  if (index == 0) {
                    Navigator.pushReplacementNamed(context, '/home');
                  } else if (index == 2) {
                    Navigator.pushReplacementNamed(context, '/children');
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// كرت لعرض بيانات طفل (اسم + مستوى + مدينة)
  Widget _card(Map<String, dynamic> item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF9F7F3),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [

          /// عناوين البيانات
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('اسم الطفل'),
                SizedBox(height: 8),
                Text('مستوى التوحد'),
                SizedBox(height: 8),
                Text('المدينة'),
              ],
            ),
          ),

          /// خط فاصل
          Container(width: 1, height: 80, color: Colors.grey),

          const SizedBox(width: 12),

          /// القيم الفعلية من البيانات
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item['name']),
                const SizedBox(height: 8),
                Text(item['level']),
                const SizedBox(height: 8),
                Text(item['city']),
              ],
            ),
          ),
        ],
      ),
    );
  }
}