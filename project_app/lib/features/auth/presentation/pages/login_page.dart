import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'reset_password_page.dart';
import '../../../home/presentation/pages/home_page.dart';
import '../manager/auth_cubit.dart';
import '../manager/auth_state.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isPasswordVisible = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: Column(
              children: [
                const Icon(
                  Icons.school_rounded,
                  size: 90,
                  color: Color(0xFF1E88E5),
                ),
                const SizedBox(height: 10),
                const Text(
                  'نظام خدمات الطلاب',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const Text(
                  'الجامعة الإماراتية',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
                const SizedBox(height: 40),

                Container(
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [
                      BoxShadow(color: Colors.black12, blurRadius: 15),
                    ],
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'تسجيل الدخول',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 30),

                      // حقل الإيميل (أو الرقم الأكاديمي حسب إعداد السيرفر)
                      _buildField(
                        'البريد الإلكتروني',
                        Icons.email_outlined,
                        controller: _emailController,
                      ),
                      const SizedBox(height: 20),

                      // حقل كلمة المرور (الرقم الأكاديمي في أول دخول)
                      _buildField(
                        'كلمة المرور',
                        Icons.lock_outline,
                        controller: _passwordController,
                        isPass: true,
                      ),
                      const SizedBox(height: 30),

                      // منطق الـ Cubit للتحكم في الزر والحالات
                      BlocConsumer<AuthCubit, AuthState>(
                        // ... داخل الـ BlocConsumer
                        listener: (context, state) {
                          if (state is AuthError) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  state.message,
                                  textAlign: TextAlign.right,
                                ),
                                backgroundColor: Colors.redAccent,
                              ),
                            );
                          }

                          if (state is AuthSuccess) {
                            if (state.user.needsPasswordReset) {
                              // ─── أول دخول: توجيه حصري لإنشاء كلمة المرور ───
                              // pushReplacement يمنع الرجوع للوجين بزر Back
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ResetPasswordPage(
                                    studentId: state.user.id,
                                    tempToken: state.user.token,
                                  ),
                                ),
                              );

                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    "هذا هو دخولك الأول، يرجى تعيين كلمة مرور جديدة",
                                  ),
                                  backgroundColor: Color(0xFF1E88E5),
                                ),
                              );
                            } else {
                              // ─── دخول عادي: التوكن محفوظ بالفعل → الرئيسية ───
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const HomeScreen(),
                                ),
                              );
                            }
                          }
                        },
                        // ... باقي الكود,
                        builder: (context, state) {
                          if (state is AuthLoading) {
                            return const CircularProgressIndicator();
                          }

                          return SizedBox(
                            width: double.infinity,
                            height: 55,
                            child: ElevatedButton(
                              onPressed: () {
                                final email = _emailController.text.trim();
                                final password = _passwordController.text
                                    .trim();

                                if (email.isEmpty || password.isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'يرجى إدخال البيانات المطلوبة',
                                      ),
                                    ),
                                  );
                                } else {
                                  // تنفيذ عملية تسجيل الدخول الفعلية
                                  context.read<AuthCubit>().login(
                                    email,
                                    password,
                                  );
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF1E88E5),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text(
                                'دخول',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField(
    String hint,
    IconData icon, {
    required TextEditingController controller,
    bool isPass = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: isPass && !_isPasswordVisible,
      textAlign: TextAlign.right,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon),
        suffixIcon: isPass
            ? IconButton(
                icon: Icon(
                  _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                ),
                onPressed: () =>
                    setState(() => _isPasswordVisible = !_isPasswordVisible),
              )
            : null,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
    );
  }
}
