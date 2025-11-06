import 'package:final_test_184/screens/auth/profile_screen.dart';
import 'package:final_test_184/screens/user/quiz_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:final_test_184/services/firestore_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class QuizListScreen extends StatefulWidget {
  @override
  _QuizListScreenState createState() => _QuizListScreenState();
}

class _QuizListScreenState extends State<QuizListScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  String userRole = 'user';

  @override
  void initState() {
    super.initState();
    _checkUserRole();
  }

  // ฟังก์ชันนี้มีไว้เผื่อในอนาคต หากต้องการแสดง UI บางอย่างต่างกัน
  // แต่สำหรับหน้านี้จะเน้นไปที่ user เป็นหลัก
  Future<void> _checkUserRole() async {
    String? uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      String role = await _firestoreService.getUserRole(uid);
      if (mounted) {
        setState(() {
          userRole = role;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Align(
          alignment: Alignment.centerRight,
          child: Text("CET QUIZ 184"),
        ),
        // --- 1. เพิ่มปุ่ม Profile ---
        actions: [
          IconButton(
            icon: Icon(Icons.person_outline),
            tooltip: 'Profile',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ProfileScreen()),
              );
            },
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        // --- 2. เติมโค้ด StreamBuilder ---
        stream: _firestoreService.getQuizzes(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(child: Text("No quizzes available right now."));
          }

          var quizzes = snapshot.data!.docs;

          return ListView.builder(
            padding: EdgeInsets.all(8),
            itemCount: quizzes.length,
            itemBuilder: (context, index) {
              var quiz = quizzes[index];
              // ดึงข้อมูลพร้อมป้องกันค่า null
              var quizTitle = quiz.get('title') ?? 'No Title';
              var quizDesc = quiz.get('description') ?? '';
              
              return Card(
                elevation: 3,
                margin: EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                child: ListTile(
                  contentPadding: EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                  title: Text(quizTitle, style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(quizDesc),
                  trailing: Icon(Icons.arrow_forward_ios),
                  // --- 3. เชื่อมต่อไปหน้าทำข้อสอบ ---
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => QuizScreen(
                          quizId: quiz.id,
                          quizTitle: quizTitle,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
      // ปุ่ม FAB จะแสดงก็ต่อเมื่อ User คนนั้นเป็น Admin (ตามโค้ดเดิม)
      // ซึ่งในทางปฏิบัติ หน้านี้ควรเป็นของผู้ใช้ทั่วไป
      floatingActionButton: userRole == 'admin'
          ? FloatingActionButton(
              onPressed: () {
                // ปกติจะไปหน้า Manage Quizzes แต่ถ้าจะให้เพิ่มจากตรงนี้ก็ได้
                // Navigator.push(context, MaterialPageRoute(builder: (_) => AddEditQuizScreen()));
              },
              child: Icon(Icons.add),
              tooltip: 'Add Quiz',
            )
          : null,
    );
  }
}