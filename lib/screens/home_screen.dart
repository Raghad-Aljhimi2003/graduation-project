import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'shared/common_widgets.dart';

/// الشاشة الرئيسية للتطبيق
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  // حفظ وقت آخر ضغط على زر الرجوع
  static DateTime? lastBackPress;

  /// التحكم في زر الرجوع (الخروج عند الضغط مرتين)
  Future<bool> _onBackPressed(BuildContext context) async {
    final now = DateTime.now();

    // إذا كانت أول ضغطة أو الفرق أكثر من ثانيتين
    if (lastBackPress == null ||
        now.difference(lastBackPress!) > const Duration(seconds: 2)) {
      lastBackPress = now;

      // عرض تنبيه للمستخدم
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اضغط مرة ثانية للخروج')),
      );

      return false; // يمنع الخروج
    }

    return true; // يسمح بالخروج
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser; // المستخدم الحالي

    return WillPopScope(
      onWillPop: () async => await _onBackPressed(context), // ربط زر الرجوع
      child: Scaffold(
        backgroundColor: AppColors.bg,
        body: Directionality(
          textDirection: TextDirection.rtl,
          child: Stack(
            children: [

              /// جلب بيانات المستخدم والمركز من Firestore
              StreamBuilder<DocumentSnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .doc(user!.uid)
                    .snapshots(),
                builder: (context, userSnapshot) {

                  // أثناء تحميل البيانات
                  if (!userSnapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  // قراءة بيانات المستخدم
                  final userData =
                      userSnapshot.data!.data() as Map<String, dynamic>? ?? {};

                  /// جلب بيانات الأطفال
                  return StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('children') // جدول الأطفال
                        .snapshots(),
                    builder: (context, childrenSnapshot) {

                      // أثناء تحميل بيانات الأطفال
                      if (!childrenSnapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final docs = childrenSnapshot.data!.docs;

                      int total = docs.length; // العدد الكلي
                      int boys = 0;
                      int girls = 0;

                      Map<String, int> cityCount = {}; // عدد الأطفال لكل مدينة

                      for (var doc in docs) {
                        final data = doc.data() as Map<String, dynamic>;

                        /// حساب عدد الذكور والإناث
                        if (data['gender'] == 'male') boys++;
                        if (data['gender'] == 'female') girls++;

                        /// حساب عدد الأطفال في كل مدينة
                        String city = data['city'] ?? 'غير معروف';
                        cityCount[city] = (cityCount[city] ?? 0) + 1;
                      }

                      /// تحديد المدينة الأعلى تسجيل
                      String topCity = '';
                      int max = 0;

                      cityCount.forEach((city, count) {
                        if (count > max) {
                          max = count;
                          topCity = city;
                        }
                      });

                      // حساب النسبة
                      double percentage =
                      total == 0 ? 0 : max / total;

                      return Column(
                        children: [

                          /// الهيدر مع اسم المركز
                          MainHeader(
                            title: userData['centerName'] ?? 'اسم المركز',
                          ),

                          const SizedBox(height: 12),

                          /// كرت إحصائيات الأطفال
                          _childrenCard(total, boys, girls),

                          const SizedBox(height: 16),

                          /// كرت المدينة الأكثر تسجيل
                          _cityCard(topCity, percentage),

                          const Spacer(),
                          const SizedBox(height: 90),
                        ],
                      );
                    },
                  );
                },
              ),

              /// شريط التنقل السفلي
              Positioned(
                bottom: 20,
                left: 0,
                right: 0,
                child: const AppBottomNav(currentIndex: 0),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// كرت يعرض عدد الأطفال والذكور والإناث
  Widget _childrenCard(int total, int boys, int girls) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          const Text(
            'عدد الأطفال المستخدمين للتطبيق',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),

          const SizedBox(height: 10),

          // عرض العدد الكلي
          Text(
            '$total',
            style: const TextStyle(
              fontSize: 42,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(height: 10),

          // عرض الذكور والإناث
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Column(
                children: [
                  const Text('الذكور'),
                  Text('$boys'),
                ],
              ),
              Column(
                children: [
                  const Text('الإناث'),
                  Text('$girls'),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// كرت يعرض المدينة الأعلى تسجيل مع النسبة
  Widget _cityCard(String city, double percentage) {
    final percent = (percentage * 100).round();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFEAF3FA),
            Color(0xFFD6E8F5),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          const Text(
            'المدينة الأكثر تسجيل',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(height: 14),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [

              /// عرض النسبة واسم المدينة
              Column(
                children: [
                  Text(
                    '$percent%',
                    style: const TextStyle(
                      color: Color(0xFFF3A228),
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(city),
                ],
              ),

              /// مؤشر دائري يمثل النسبة
              SizedBox(
                width: 75,
                height: 75,
                child: CircularProgressIndicator(
                  value: percentage,
                  strokeWidth: 8,
                  backgroundColor: Colors.grey.shade300,
                  valueColor: const AlwaysStoppedAnimation(
                    Color(0xFFF3A228),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}