import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'shared/common_widgets.dart';
import 'center_info_screen.dart';

/// شاشة إنشاء حساب جديد
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {

  /// Controllers لقراءة القيم من الحقول
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool isLoading = false; // حالة التحميل

  @override
  void dispose() {
    // تحرير الذاكرة عند إغلاق الصفحة
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// ================= REGISTER =================
  /// إنشاء حساب جديد باستخدام البريد وكلمة المرور
  Future<void> register() async {

    // قراءة القيم من الحقول
    final username = _usernameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    /// التحقق من اسم المستخدم
    if (username.isEmpty) {
      await _showDialog('تنبيه', 'ادخلي اسم المستخدم');
      return;
    }

    /// التحقق من صحة البريد
    if (!email.contains('@') || !email.contains('.')) {
      await _showDialog('تنبيه', 'البريد الإلكتروني غير صحيح');
      return;
    }

    /// التحقق من كلمة المرور
    if (password.length < 6) {
      await _showDialog('تنبيه', 'كلمة المرور ضعيفة');
      return;
    }

    try {
      setState(() => isLoading = true); // تشغيل التحميل

      /// إنشاء الحساب في Firebase Authentication
      final userCredential =
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = userCredential.user!.uid;

      /// حفظ بيانات المستخدم في Firestore
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .set({
        'username': username,
        'email': email,
      });

      if (!mounted) return;

      /// الانتقال لصفحة إدخال بيانات المركز
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const CenterInfoScreen()),
      );

    } catch (e) {
      if (mounted) setState(() => isLoading = false);
      await _showDialog('خطأ', 'فشل إنشاء الحساب');
    }
  }

  /// ================= GOOGLE =================
  /// تسجيل الدخول باستخدام Google (يسوي تسجيل أو دخول تلقائي)
  Future<void> signInWithGoogle() async {
    try {
      setState(() => isLoading = true);

      /// فتح حسابات Google
      final GoogleSignInAccount? googleUser =
      await GoogleSignIn().signIn();

      // في حال المستخدم ألغى العملية
      if (googleUser == null) {
        setState(() => isLoading = false);
        return;
      }

      /// الحصول على بيانات المصادقة
      final googleAuth = await googleUser.authentication;

      /// إنشاء Credential لاستخدامه في Firebase
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      /// تسجيل الدخول في Firebase
      final userCredential =
      await FirebaseAuth.instance.signInWithCredential(credential);

      final user = userCredential.user;

      /// التحقق هل المستخدم موجود مسبقاً في قاعدة البيانات
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .get();

      /// مستخدم جديد
      if (!doc.exists) {

        /// حفظ بياناته الأولية
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .set({
          'username': user.displayName ?? '',
          'email': user.email ?? '',
        });

        if (!mounted) return;

        /// يذهب لإكمال البيانات
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const CenterInfoScreen(),
          ),
        );

      } else {

        /// مستخدم قديم → يدخل مباشرة للصفحة الرئيسية
        if (!mounted) return;

        Navigator.pushNamedAndRemoveUntil(
          context,
          '/home',
              (route) => false,
        );
      }

    } catch (e) {
      if (mounted) setState(() => isLoading = false);
      await _showDialog('خطأ', 'فشل تسجيل الدخول بقوقل');
    }
  }

  /// ================= DIALOG =================
  /// عرض رسالة تنبيه أو خطأ
  Future<void> _showDialog(String title, String message) async {
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('موافق'),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    // ارتفاع الكيبورد لرفع المحتوى عند الكتابة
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
            Positioned(top: -40,left: -60,
                child: Image.asset('assets/decor/top_blue_border.png', width: 200)),
            Positioned(top: -240,left: -20,
                child: Image.asset('assets/decor/top_orange_border.png', width: 220)),
            Positioned(top: -10,left: -40,
                child: Image.asset('assets/decor/top_blue_fill.png', width: 130)),

            /// الزخارف السفلية
            Positioned(bottom: -90,right: -80,
                child: Image.asset('assets/decor/bottom_blue_border.png', width: 200)),
            Positioned(bottom: -90,right: -75,
                child: Image.asset('assets/decor/bottom_orange_border.png', width: 240)),
            Positioned(bottom: -15,right: -20,
                child: Image.asset('assets/decor/bottom_blue_fill.png', width: 120)),

            /// المحتوى الرئيسي
            SafeArea(
              child: AnimatedPadding(
                duration: const Duration(milliseconds: 200),
                padding: EdgeInsets.only(bottom: keyboard),
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [

                        const SizedBox(height: 100),

                        /// عنوان الصفحة
                        const Text(
                          'إنشاء حساب جديد',
                          style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
                        ),

                        const SizedBox(height: 30),

                        /// الكارد
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(26),
                            border: Border.all(color: const Color(0xFFD8E7EE)),
                          ),
                          child: Column(
                            children: [

                              MainInput(hint: 'اسم المستخدم', controller: _usernameController),
                              const SizedBox(height: 18),

                              MainInput(hint: 'البريد الإلكتروني', controller: _emailController),
                              const SizedBox(height: 18),

                              MainInput(
                                hint: 'كلمة المرور',
                                controller: _passwordController,
                                isPassword: true,
                              ),

                              const SizedBox(height: 30),

                              /// زر التسجيل أو مؤشر التحميل
                              isLoading
                                  ? const CircularProgressIndicator()
                                  : MainButton(
                                text: 'حفظ ومتابعة',
                                onTap: register,
                                color: const Color(0xFF78B7F0),
                              ),

                              const SizedBox(height: 18),

                              /// تسجيل عبر Google
                              const Text('أو تسجيل باستخدام'),
                              const SizedBox(height: 10),

                              GestureDetector(
                                onTap: signInWithGoogle,
                                child: SvgPicture.asset(
                                  'assets/icons/Google.svg',
                                  width: 48,
                                ),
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