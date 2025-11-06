import 'package:flutter/material.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed; // ใช้ VoidCallback? เพื่อให้สามารถ disable ปุ่มได้โดยส่งค่า null
  final bool isLoading;

  const CustomButton({
    Key? key,
    required this.text,
    required this.onPressed,
    this.isLoading = false, // ค่าเริ่มต้นคือไม่ได้โหลด
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: isLoading ? null : onPressed, // ถ้ากำลังโหลด ให้ disable ปุ่ม
      style: ElevatedButton.styleFrom(
        minimumSize: Size(double.infinity, 50), // ทำให้ปุ่มกว้างเต็มจอและสูง 50
        padding: EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12), // ทำให้ขอบมน
        ),
      ),
      child: isLoading
          ? CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            )
          : Text(
              text,
              style: TextStyle(fontSize: 18),
            ),
    );
  }
}