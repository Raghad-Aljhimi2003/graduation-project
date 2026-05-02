import 'package:flutter/material.dart';
import 'shared/common_widgets.dart';

/// شاشة عرض أطفال المركز
class ChildrenScreen extends StatefulWidget {
  const ChildrenScreen({super.key});

  @override
  State<ChildrenScreen> createState() => _ChildrenScreenState();
}

class _ChildrenScreenState extends State<ChildrenScreen> {

  /// Controller لحقل البحث
  final TextEditingController searchController = TextEditingController();

  /// القائمة الكاملة للأطفال
  List<Map<String, dynamic>> allChildren = [];

  /// القائمة بعد التصفية (البحث)
  List<Map<String, dynamic>> filtered = [];

  bool isLoading = true; // حالة التحميل

  @override
  void initState() {
    super.initState();
    loadChildren(); // تحميل البيانات عند فتح الصفحة
  }

  /// ================= LOAD DATA =================
  /// جلب بيانات الأطفال (حالياً بيانات تجريبية وقابلة للربط مع Firebase)
  Future<void> loadChildren() async {

    await Future.delayed(const Duration(seconds: 1)); // محاكاة تحميل

    final data = [
      {'name': 'محمد صالح'},
      {'name': 'سارة علي'},
      {'name': 'أحمد حسن'},
    ];

    setState(() {
      allChildren = data; // تخزين البيانات الأصلية
      filtered = data; // عرضها مباشرة
      isLoading = false; // إيقاف التحميل
    });
  }

  /// ================= SEARCH =================
  /// تصفية الأطفال حسب النص المدخل
  void search(String value) {
    final query = value.toLowerCase();

    setState(() {
      filtered = allChildren.where((e) {
        return e['name'].toLowerCase().contains(query);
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

                /// الهيدر العلوي
                MainHeader(
                  title: 'أطفال المركز',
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

                /// عرض القائمة
                Expanded(
                  child: isLoading
                      ? const Center(
                    child: CircularProgressIndicator(), // أثناء التحميل
                  )
                      : filtered.isEmpty
                      ? const Center(
                    child: Text('لا يوجد أطفال'), // في حال لا توجد نتائج
                  )
                      : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filtered.length,
                    itemBuilder: (context, i) {
                      return _item(filtered[i]); // عرض كل عنصر
                    },
                  ),
                ),

                const SizedBox(height: 90), // مسافة أسفل القائمة
              ],
            ),

            /// شريط التنقل السفلي
            Positioned(
              bottom: 20,
              left: 0,
              right: 0,
              child: AppBottomNav(
                currentIndex: 2, // الصفحة الحالية
                onTap: (index) {
                  if (index == 0) {
                    Navigator.pushReplacementNamed(context, '/home');
                  } else if (index == 1) {
                    Navigator.pushReplacementNamed(context, '/report');
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// عنصر واحد يمثل طفل في القائمة
  Widget _item(Map<String, dynamic> child) {
    return GestureDetector(
      onTap: () {
        // الانتقال لصفحة تفاصيل الطفل مع إرسال البيانات
        Navigator.pushNamed(
          context,
          '/childDetails',
          arguments: child,
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          children: [

            /// أيقونة توضيحية
            const Icon(Icons.folder, color: Colors.orange, size: 30),

            const SizedBox(width: 12),

            /// عرض اسم الطفل
            Expanded(
              child: Text(
                child['name'],
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}