import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'shared/common_widgets.dart';

/// شاشة إدخال بيانات المركز
class CenterInfoScreen extends StatefulWidget {
  const CenterInfoScreen({super.key});

  @override
  State<CenterInfoScreen> createState() => _CenterInfoScreenState();
}

class _CenterInfoScreenState extends State<CenterInfoScreen> {

  /// Controllers لقراءة النصوص من الحقول
  final nameController = TextEditingController();
  final cityController = TextEditingController();
  final codeController = TextEditingController();

  bool isLoading = false; // للتحكم في حالة التحميل

  @override
  void dispose() {
    // تحرير الذاكرة الخاصة بالـ controllers عند إغلاق الصفحة
    nameController.dispose();
    cityController.dispose();
    codeController.dispose();
    super.dispose();
  }

  /// ================= SAVE =================
  /// دالة حفظ البيانات في Firebase
  Future<void> _save() async {

    // قراءة القيم من الحقول مع حذف الفراغات
    final name = nameController.text.trim();
    final city = cityController.text.trim();
    final code = codeController.text.trim();

    /// التحقق من إدخال اسم المركز
    if (name.isEmpty) {
      await _showDialog('تنبيه', 'ادخل اسم المركز');
      return;
    }

    /// التحقق من إدخال المدينة
    if (city.isEmpty) {
      await _showDialog('تنبيه', 'ادخل المدينة');
      return;
    }

    try {
      setState(() => isLoading = true); // تشغيل التحميل

      // الحصول على المستخدم الحالي
      final user = FirebaseAuth.instance.currentUser;

      /// تحديث بيانات المستخدم في Firestore
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .update({
        'centerName': name,
        'city': city,
        'code': code,
      });

      if (!mounted) return;

      // إيقاف التحميل بعد الانتهاء
      setState(() => isLoading = false);

      // عرض رسالة نجاح
      await _showDialog('تم', 'تم حفظ البيانات بنجاح');

      if (!mounted) return;

      // الانتقال إلى الصفحة الرئيسية مع حذف الصفحات السابقة
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/home',
            (route) => false,
      );

    } catch (e) {
      // في حال حدوث خطأ أثناء الحفظ
      if (mounted) setState(() => isLoading = false);
      await _showDialog('خطأ', 'فشل حفظ البيانات');
    }
  }

  /// ================= DIALOG =================
  /// نافذة منبثقة لعرض رسالة (نجاح أو خطأ)
  Future<void> _showDialog(String title, String message) async {
    await showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F0EA),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFD8E7EE), width: 2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              /// أيقونة حسب نوع الرسالة
              Icon(
                title == 'خطأ' ? Icons.error : Icons.check_circle,
                color: title == 'خطأ' ? Colors.red : Colors.green,
                size: 40,
              ),

              const SizedBox(height: 10),

              /// عنوان الرسالة
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),

              const SizedBox(height: 10),

              /// محتوى الرسالة
              Text(
                message,
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 20),

              /// زر إغلاق النافذة
              MainButton(
                text: 'موافق',
                onTap: () => Navigator.pop(context),
                color: const Color(0xFF78B7F0),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// ================= UI =================
  @override
  Widget build(BuildContext context) {

    // قيمة ارتفاع الكيبورد (عشان نرفع المحتوى عند الكتابة)
    final keyboard = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F0EA),
      resizeToAvoidBottomInset: false,
      body: Directionality(
        textDirection: TextDirection.rtl, // اتجاه عربي
        child: Stack(
          children: [

            /// الخلفية
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(color: Color(0xFFF5F0EA)),
              ),
            ),

            /// الزخارف العلوية
            Positioned(
              top: -40,
              left: -60,
              child: Image.asset(
                'assets/decor/top_blue_border.png',
                width: 200,
              ),
            ),
            Positioned(
              top: -240,
              left: -20,
              child: Image.asset(
                'assets/decor/top_orange_border.png',
                width: 220,
              ),
            ),
            Positioned(
              top: -10,
              left: -40,
              child: Image.asset(
                'assets/decor/top_blue_fill.png',
                width: 130,
              ),
            ),

            /// الزخارف السفلية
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
              child: AnimatedPadding(
                duration: const Duration(milliseconds: 200),
                padding: EdgeInsets.only(bottom: keyboard), // رفع المحتوى عند ظهور الكيبورد
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [

                        const SizedBox(height: 100),

                        /// عنوان الصفحة
                        const Text(
                          'إدخال بيانات المركز',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                          ),
                        ),

                        const SizedBox(height: 30),

                        /// كارد يحتوي على الحقول
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(26),
                            border: Border.all(
                              color: const Color(0xFFD8E7EE),
                            ),
                          ),
                          child: Column(
                            children: [

                              /// إدخال اسم المركز
                              MainInput(
                                hint: 'اسم المركز',
                                controller: nameController,
                              ),

                              const SizedBox(height: 18),

                              /// إدخال المدينة
                              MainInput(
                                hint: 'المدينة',
                                controller: cityController,
                              ),

                              const SizedBox(height: 18),

                              /// إدخال رمز المركز (اختياري)
                              MainInput(
                                hint: 'رمز المركز (اختياري)',
                                controller: codeController,
                              ),

                              const SizedBox(height: 30),

                              /// عرض مؤشر تحميل أو زر الحفظ
                              isLoading
                                  ? const CircularProgressIndicator()
                                  : MainButton(
                                text: 'حفظ ومتابعة',
                                onTap: _save,
                                color: const Color(0xFF78B7F0),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 60),
                      ],
                    ),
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