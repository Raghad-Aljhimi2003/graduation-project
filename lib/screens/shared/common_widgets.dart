import 'package:flutter/material.dart';

/// ================= STATS =================
/// يحتوي على بيانات الإحصائيات المستخدمة داخل التطبيق
class StatsState {
  static int totalChildren = 33; // العدد الإجمالي للأطفال
  static int boys = 18; // عدد الأولاد
  static int girls = 15; // عدد البنات

  static double percentage = 0.7; // نسبة عامة (مثل نسبة إنجاز)
  static String city = 'تريم'; // اسم المدينة
}

/// ================= APP STATE =================
/// تخزين بيانات المستخدم والمركز لاستخدامها بين الصفحات
class AppState {
  static String userName = ''; // اسم المستخدم
  static String centerName = ''; // اسم المركز
  static String city = ''; // المدينة
}

/// ================= COLORS =================
/// تعريف الألوان المستخدمة لتوحيد التصميم
class AppColors {
  static const primary = Color(0xFF7FB2DB); // اللون الأساسي
  static const bg = Color(0xFFF5F0EA); // لون الخلفية
  static const text = Color(0xFF2F3B3A); // لون النصوص
}

/// ================= HEADER =================
/// هيدر بسيط يعتمد على MainHeader
class AppHeader extends StatelessWidget {
  final String title;

  const AppHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return MainHeader(title: title, showBack: false); // بدون زر رجوع
  }
}

/// الهيدر الرئيسي المستخدم في الصفحات
class MainHeader extends StatelessWidget {
  final String title;
  final bool showBack; // التحكم في إظهار زر الرجوع
  final bool showSettings; // التحكم في إظهار الإعدادات

  const MainHeader({
    super.key,
    required this.title,
    this.showBack = false,
    this.showSettings = true,
  });

  @override
  Widget build(BuildContext context) {

    // الحصول على اسم الصفحة الحالية
    final currentRoute = ModalRoute.of(context)?.settings.name;

    // تحديد الصفحات التي يتم فيها إخفاء زر الإعدادات
    bool hideSettings =
        currentRoute == '/settings' ||
            currentRoute == '/profile' ||
            currentRoute == '/about';

    return Container(
      height: 230,
      width: double.infinity,
      decoration: const BoxDecoration(
        // خلفية متدرجة للهيدر
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF5FA4E0),
            Color(0xFF7FBEEA),
            Color(0xFFB9DDF5),
          ],
        ),
        // انحناء من الأسفل
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(45),
          bottomRight: Radius.circular(45),
        ),
      ),
      child: SafeArea(
        // لمنع تداخل المحتوى مع شريط النظام
        child: Stack(
          children: [

            /// زر الإعدادات (يظهر في الصفحات المسموح بها فقط)
            if (showSettings && !hideSettings)
              Positioned(
                top: 12,
                right: 16,
                child: GestureDetector(
                  onTap: () {
                    Navigator.pushNamed(context, '/settings'); // الانتقال للإعدادات
                  },
                  child: const Icon(
                    Icons.settings,
                    color: Colors.white,
                    size: 26,
                  ),
                ),
              ),

            /// زر الرجوع
            if (showBack)
              Positioned(
                top: 12,
                left: 16,
                child: GestureDetector(
                  onTap: () => Navigator.pop(context), // الرجوع للصفحة السابقة
                  child: const Icon(
                    Icons.arrow_back_ios_new,
                    color: Colors.white,
                  ),
                ),
              ),

            /// عنصر تصميم لإضافة شكل جمالي
            Positioned(
              top: 70,
              right: 80,
              child: Transform.rotate(
                angle: 0.3,
                child: Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.25),
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ),

            /// عنوان الصفحة في المنتصف
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 40,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.95),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: Colors.black,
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

/// ================= FORM =================
/// حاوية مخصصة لتنسيق الفورم بشكل موحد
class FormContainer extends StatelessWidget {
  final Widget child;

  const FormContainer({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18), // مسافة داخلية
      decoration: BoxDecoration(
        color: AppColors.bg,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0xFFD6EAF3)),
      ),
      child: child,
    );
  }
}

/// ================= INPUT =================
/// حقل إدخال يدعم النص العادي وكلمة المرور
class MainInput extends StatefulWidget {
  final String hint;
  final bool isPassword;
  final TextEditingController? controller;
  final Widget? suffixIcon;

  const MainInput({
    super.key,
    required this.hint,
    this.isPassword = false,
    this.controller,
    this.suffixIcon,
  });

  @override
  State<MainInput> createState() => _MainInputState();
}

class _MainInputState extends State<MainInput> {

  bool obscure = true; // للتحكم بإظهار/إخفاء كلمة المرور

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      obscureText: widget.isPassword ? obscure : false,
      textAlign: TextAlign.right,
      decoration: InputDecoration(
        labelText: widget.hint,
        filled: true,
        fillColor: Colors.white,

        // في حال كان الحقل كلمة مرور يظهر زر إظهار/إخفاء
        suffixIcon: widget.isPassword
            ? IconButton(
          icon: Icon(
            obscure ? Icons.visibility_off : Icons.visibility,
          ),
          onPressed: () {
            setState(() => obscure = !obscure);
          },
        )
            : widget.suffixIcon,

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}

/// ================= TITLE =================
/// عنوان فرعي يستخدم داخل الأقسام
class SectionTitle extends StatelessWidget {
  final String text;

  const SectionTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: Text(
        text,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      ),
    );
  }
}

/// ================= INPUT FIELD =================
/// يجمع بين عنوان + حقل إدخال
class InputField extends StatelessWidget {
  final String title;
  final String hint;
  final bool isPassword;
  final TextEditingController? controller;

  const InputField({
    super.key,
    required this.title,
    required this.hint,
    this.isPassword = false,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SectionTitle(title),
        const SizedBox(height: 10),
        MainInput(
          hint: hint,
          isPassword: isPassword,
          controller: controller,
        ),
      ],
    );
  }
}

/// ================= BUTTON =================
/// زر رئيسي قابل لإعادة الاستخدام
class MainButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  final Color? color;

  const MainButton({
    super.key,
    required this.text,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: MediaQuery.of(context).size.width * 0.6,
        height: 55,
        child: ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
            backgroundColor: color ?? const Color(0xFF7FB2DB),
            elevation: 4,
            shadowColor: Colors.black26,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(25),
            ),
          ),
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

/// ================= TEXT LINK =================
/// نص قابل للنقر يستخدم كزر بسيط
class TextButtonLink extends StatelessWidget {
  final String text;
  final VoidCallback onTap;

  const TextButtonLink({
    super.key,
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Text(text),
    );
  }
}

/// ================= NAV =================
/// شريط تنقل سفلي للتنقل بين الصفحات
class AppBottomNav extends StatelessWidget {
  final int currentIndex;
  final Function(int)? onTap;

  const AppBottomNav({
    super.key,
    required this.currentIndex,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.85,
        height: 65,
        decoration: BoxDecoration(
          color: const Color(0xFFF3A228),
          borderRadius: BorderRadius.circular(40),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _item(context, Icons.bar_chart, 0, '/home'),
            _item(context, Icons.description, 1, '/report'),
            _item(context, Icons.child_care, 2, '/children'),
          ],
        ),
      ),
    );
  }

  /// عنصر واحد داخل شريط التنقل
  Widget _item(BuildContext context, IconData icon, int index, String route) {
    final selected = currentIndex == index;

    return GestureDetector(
      onTap: () {
        if (onTap != null) {
          onTap!(index);
        } else {
          if (!selected) {
            Navigator.pushReplacementNamed(context, route);
          }
        }
      },
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: selected
              ? Colors.white.withOpacity(0.3)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Icon(icon, color: Colors.white),
      ),
    );
  }
}

/// ================= PROGRESS =================
/// مؤشر دائري لعرض النسبة
class ProgressRing extends StatelessWidget {
  final double value;

  const ProgressRing({super.key, required this.value});

  @override
  Widget build(BuildContext context) {
    return CircularProgressIndicator(value: value);
  }
}

/// ================= CARD =================
/// حاوية بتصميم كارد تستخدم في عدة أماكن
class AppCard extends StatelessWidget {
  final Widget child;

  const AppCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE9EDF7),
        borderRadius: BorderRadius.circular(22),
      ),
      child: child,
    );
  }
}

/// ================= TILE =================
/// عنصر قابل للنقر داخل الكارد
class SettingsTile extends StatelessWidget {
  final String title;
  final VoidCallback onTap;

  const SettingsTile({
    super.key,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColors.text,
          ),
        ),
      ),
    );
  }
}

/// ================= INFO ROW =================
/// صف لعرض معلومة (عنوان + قيمة)
class InfoRow extends StatelessWidget {
  final String title;
  final String value;

  const InfoRow({
    super.key,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

/// ================= LOGOUT BUTTON =================
/// زر مخصص لتسجيل الخروج
class LogoutButton extends StatelessWidget {
  final VoidCallback onTap;

  const LogoutButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFFFF7A00),
          ),
        ),
        child: const Center(
          child: Text(
            'تسجيل الخروج',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              color: Color(0xFFFF7A00),
            ),
          ),
        ),
      ),
    );
  }
}

/// ================= DIALOG =================
/// دالة لعرض رسالة تنبيه أو خطأ
void showAppDialog(
    BuildContext context, {
      required String title,
      required String message,
      bool isError = true,
    }) {
  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      title: Text(
        title,
        textAlign: TextAlign.right,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      content: Text(
        message,
        textAlign: TextAlign.right,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context), // إغلاق النافذة
          child: const Text('حسناً'),
        ),
      ],
    ),
  );
}