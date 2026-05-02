import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'shared/common_widgets.dart';
import 'center_info_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {

  /// Controllers لقراءة البيانات
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool isLoading = false;

  /// ================= LOGIN =================
  /// تسجيل الدخول بالبريد وكلمة المرور
  Future<void> login() async {

    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    /// التحقق من البريد
    if (email.isEmpty) {
      _showDialog('تنبيه', 'يرجى إدخال البريد الإلكتروني');
      return;
    }

    if (!email.contains('@') || !email.contains('.')) {
      _showDialog('تنبيه', 'البريد الإلكتروني غير صحيح');
      return;
    }

    /// التحقق من كلمة المرور
    if (password.isEmpty) {
      _showDialog('تنبيه', 'يرجى إدخال كلمة المرور');
      return;
    }

    if (password.length < 6) {
      _showDialog('تنبيه', 'كلمة المرور قصيرة');
      return;
    }

    try {
      setState(() => isLoading = true);

      /// تسجيل الدخول في Firebase
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (mounted) setState(() => isLoading = false);

      /// الانتقال للصفحة الرئيسية
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/home',
            (route) => false,
      );

    } catch (e) {
      if (mounted) setState(() => isLoading = false);
      _showDialog('خطأ', 'فشل تسجيل الدخول');
    }
  }

  /// ================= GOOGLE =================
  /// تسجيل الدخول باستخدام Google
  Future<void> signInWithGoogle() async {
    try {
      setState(() => isLoading = true);

      /// فتح حساب Google
      final GoogleSignInAccount? googleUser =
      await GoogleSignIn().signIn();

      // إذا المستخدم ألغى العملية
      if (googleUser == null) {
        setState(() => isLoading = false);
        return;
      }

      /// بيانات المصادقة
      final googleAuth = await googleUser.authentication;

      /// تحويلها إلى Credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      /// تسجيل الدخول في Firebase
      final userCredential =
      await FirebaseAuth.instance.signInWithCredential(credential);

      final user = userCredential.user;

      /// التحقق هل المستخدم مسجل سابقاً
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .get();

      /// مستخدم جديد
      if (!doc.exists) {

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

        /// مستخدم قديم → يدخل مباشرة
        if (!mounted) return;

        Navigator.pushNamedAndRemoveUntil(
          context,
          '/home',
              (route) => false,
        );
      }

    } catch (e) {
      if (mounted) setState(() => isLoading = false);
      _showDialog('خطأ', 'فشل تسجيل الدخول بقوقل');
    }
  }

  /// ================= DIALOG =================
  void _showDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('حسناً'),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    final keyboard = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      backgroundColor: AppColors.bg,
      resizeToAvoidBottomInset: false,
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Stack(
          children: [

            /// الخلفية
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(color: AppColors.bg),
              ),
            ),

            /// المحتوى
            SafeArea(
              child: AnimatedPadding(
                duration: const Duration(milliseconds: 200),
                padding: EdgeInsets.only(bottom: keyboard),
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    child: Column(
                      children: [

                        const SizedBox(height: 100),

                        const Text(
                          'تسجيل الدخول',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                          ),
                        ),

                        const SizedBox(height: 30),

                        /// الكارد
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(26),
                            border: Border.all(color: const Color(0xFFBFE6F3)),
                          ),
                          child: Column(
                            children: [

                              MainInput(
                                hint: 'البريد الإلكتروني',
                                controller: emailController,
                              ),

                              const SizedBox(height: 20),

                              MainInput(
                                hint: 'كلمة المرور',
                                controller: passwordController,
                                isPassword: true,
                              ),

                              const SizedBox(height: 30),

                              /// زر تسجيل الدخول
                              isLoading
                                  ? const CircularProgressIndicator()
                                  : MainButton(
                                text: 'تسجيل الدخول',
                                onTap: login,
                              ),

                              const SizedBox(height: 18),

                              /// Google login
                              const Text('أو تسجيل الدخول باستخدام'),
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