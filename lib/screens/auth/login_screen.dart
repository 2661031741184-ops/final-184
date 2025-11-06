import 'package:final_test_184/screens/auth/register_screen.dart';
import 'package:final_test_184/services/auth_service.dart';
import 'package:final_test_184/widgets/custom_button.dart';
import 'package:final_test_184/widgets/custom_textfield.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  Future<void> _loginUser() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() {
      _isLoading = true;
    });

    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      // **เงื่อนไขพิเศษสำหรับ Admin**
      if (_emailController.text == 'admin' && _passwordController.text == 'admin') {
        // **สำคัญ:** ควรใช้ Email และ Password จริงของ Admin ที่ได้สร้างไว้ใน Firebase
        await authService.signIn('admin@cet208.quiz', 'password123');
      } else {
        await authService.signIn(_emailController.text, _passwordController.text);
      }
      // AuthWrapper จะจัดการเปลี่ยนหน้าให้อัตโนมัติเมื่อ login สำเร็จ
    } on FirebaseAuthException catch (e) {
      // แสดงข้อความแจ้งเตือนถ้า login ไม่สำเร็จ
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message ?? "An unknown error occurred."),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      // หยุดการโหลดเสมอ ไม่ว่าจะสำเร็จหรือล้มเหลว
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Welcome", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  Text("Sign in to continue", style: TextStyle(fontSize: 16, color: Colors.grey)),
                  SizedBox(height: 40),
                  
                  // --- ใช้ CustomTextField ---
                  CustomTextField(
                    controller: _emailController,
                    labelText: "Email",
                    validator: (value) => value!.isEmpty ? 'Please enter an email' : null,
                  ),
                  SizedBox(height: 20),
                  CustomTextField(
                    controller: _passwordController,
                    labelText: "Password",
                    isPassword: true,
                    validator: (value) => value!.isEmpty ? 'Please enter a password' : null,
                  ),
                  SizedBox(height: 40),
                  
                  // --- ใช้ CustomButton ---
                  CustomButton(
                    text: "Login",
                    isLoading: _isLoading,
                    onPressed: _loginUser,
                  ),
                  SizedBox(height: 20),
                  
                  // --- เพิ่มปุ่ม Create Account ---
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("Don't have an account?"),
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => RegisterScreen()),
                          );
                        },
                        child: Text("Create account"),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}