import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'shared/common_widgets.dart';

/// شاشة الملف الشخصي (تعديل بيانات المستخدم والمركز)
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {

  /// Controllers لعرض وتعديل البيانات
  final nameController = TextEditingController();
  final centerController = TextEditingController();
  final cityController = TextEditingController();

  bool isSaving = false; // حالة الحفظ

  @override
  void dispose() {
    // تحرير الذاكرة عند إغلاق الصفحة
    nameController.dispose();
    centerController.dispose();
    cityController.dispose();
    super.dispose();
  }

  /// ================= SAVE =================
  /// حفظ التعديلات في Firebase
  Future<void> _save() async {

    // التحقق من إدخال الاسم
    if (nameController.text.isEmpty) {
      _showError('ادخل الاسم');
      return;
    }

    try {
      setState(() => isSaving = true); // تشغيل التحميل

      final user = FirebaseAuth.instance.currentUser;

      /// تحديث بيانات المستخدم في Firestore
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .update({
        'username': nameController.text.trim(),
        'centerName': centerController.text.trim(),
        'city': cityController.text.trim(),
      });

      /// عرض رسالة نجاح
      _showSuccess('تم حفظ البيانات');

    } catch (e) {
      /// في حال فشل الحفظ
      _showError('فشل الحفظ');
    } finally {
      if (mounted) setState(() => isSaving = false); // إيقاف التحميل
    }
  }

  /// عرض رسالة خطأ
  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  /// عرض رسالة نجاح
  void _showSuccess(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    final user = FirebaseAuth.instance.currentUser; // المستخدم الحالي

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Directionality(
        textDirection: TextDirection.rtl, // اتجاه عربي
        child: StreamBuilder<DocumentSnapshot>(
          // الاستماع لبيانات المستخدم بشكل مباشر
          stream: FirebaseFirestore.instance
              .collection('users')
              .doc(user!.uid)
              .snapshots(),
          builder: (context, snapshot) {

            // أثناء تحميل البيانات
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final data =
                snapshot.data!.data() as Map<String, dynamic>? ?? {};

            /// تحديث القيم داخل الحقول تلقائياً من قاعدة البيانات
            nameController.text = data['username'] ?? '';
            centerController.text = data['centerName'] ?? '';
            cityController.text = data['city'] ?? '';

            return Column(
              children: [

                /// الهيدر
                const MainHeader(
                  title: 'الملف الشخصي',
                  showBack: true,
                ),

                const SizedBox(height: 16),

                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [

                      /// كرت بيانات المركز (قابل للتعديل)
                      AppCard(
                        child: Column(
                          children: [
                            const SectionTitle('بيانات المركز'),
                            const SizedBox(height: 12),

                            InputField(
                              title: 'اسم المركز',
                              hint: 'ادخل اسم المركز',
                              controller: centerController,
                            ),

                            const SizedBox(height: 12),

                            InputField(
                              title: 'المحافظة',
                              hint: 'ادخل المحافظة',
                              controller: cityController,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      /// كرت بيانات المستخدم
                      AppCard(
                        child: Column(
                          children: [
                            const SectionTitle('بيانات المستخدم'),
                            const SizedBox(height: 12),

                            InputField(
                              title: 'الاسم',
                              hint: 'ادخل الاسم',
                              controller: nameController,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      /// زر الحفظ أو مؤشر التحميل
                      isSaving
                          ? const Center(child: CircularProgressIndicator())
                          : MainButton(
                        text: 'حفظ التعديلات',
                        onTap: _save,
                      ),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}