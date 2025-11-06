import 'package:final_test_184/services/auth_service.dart';
import 'package:final_test_184/services/firestore_service.dart';
import 'package:final_test_184/widgets/custom_button.dart';
import 'package:final_test_184/widgets/custom_textfield.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class RegisterScreen extends StatefulWidget {
  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  Future<void> _registerUser() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() { _isLoading = true; });

    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      User? user = await authService.signUp(
        _emailController.text.trim(), // .trim() เพื่อลบช่องว่าง
        _passwordController.text.trim(),
      );

      if (user != null) {
        // สร้างข้อมูล user ใน Firestore
        await FirestoreService().createUser(user.uid, _emailController.text.trim());
        
        // กลับไปหน้าก่อนหน้า (Login)
        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Account created successfully! Please log in."), backgroundColor: Colors.green),
          );
        }
      }
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message ?? "Registration failed."), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) {
        setState(() { _isLoading = false; });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Create Account"),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // --- เพิ่ม UI ส่วนหัว ---
                Text("Get Started", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                SizedBox(height: 8),
                Text("Create your account to continue", style: TextStyle(fontSize: 16, color: Colors.grey)),
                SizedBox(height: 40),

                // --- เพิ่มฟอร์มกรอกข้อมูล ---
                CustomTextField(
                  controller: _emailController,
                  labelText: "Email",
                  validator: (value) => value!.isEmpty ? 'Please enter an email' : null,
                ),
                SizedBox(height: 20),
                CustomTextField(
                  controller: _passwordController,
                  labelText: "Password (at least 6 characters)",
                  isPassword: true,
                  validator: (value) => value!.length < 6 ? 'Password must be at least 6 characters' : null,
                ),
                SizedBox(height: 40),

                // --- ปุ่ม Register (มีอยู่แล้ว) ---
                CustomButton(
                  text: "Register",
                  isLoading: _isLoading,
                  onPressed: _registerUser,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}