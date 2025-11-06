import 'package:final_test_184/screens/admin/manage_quizzes_screen.dart'; // เดี๋ยวเราจะสร้างหน้านี้
import 'package:final_test_184/screens/admin/statistics_screen.dart';
import 'package:final_test_184/services/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: Text("Admin Dashboard"),
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () async {
              await authService.signOut();
              // AuthWrapper จะจัดการเปลี่ยนหน้ากลับไปหน้า Login เอง
            },
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ส่วนแสดงข้อมูลสรุป (Stats)
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    title: "Users",
                    // ดึงข้อมูลจำนวนผู้ใช้
                    stream: FirebaseFirestore.instance.collection('users').snapshots(),
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: StatCard(
                    title: "Quizzes",
                    // ดึงข้อมูลจำนวนข้อสอบ
                    stream: FirebaseFirestore.instance.collection('quizzes').snapshots(),
                  ),
                ),
              ],
            ),
            SizedBox(height: 24),
            // เมนูการจัดการ
            MenuCard(
              title: "Manage Quizzes",
              subtitle: "Create, edit, delete",
              icon: Icons.article,
              onTap: () {
                // ไปยังหน้าจัดการข้อสอบ (ซึ่งก็คือ QuizListScreen แต่มีสิทธิ์ admin)
                Navigator.push(context, MaterialPageRoute(builder: (_) => ManageQuizzesScreen()));
              },
            ),
            SizedBox(height: 16),
            MenuCard(
              title: "View Statistics",
              subtitle: "Scores and performance",
              icon: Icons.bar_chart,
              onTap: () {
                 Navigator.push(context, MaterialPageRoute(builder: (_) => StatisticsScreen()));
              },
            ),
          ],
        ),
      ),
    );
  }
}

// Widget สำหรับแสดงการ์ดข้อมูลสรุป
class StatCard extends StatelessWidget {
  final String title;
  final Stream<QuerySnapshot> stream;

  const StatCard({Key? key, required this.title, required this.stream}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(title, style: TextStyle(fontSize: 18, color: Colors.grey.shade700)),
            SizedBox(height: 8),
            StreamBuilder<QuerySnapshot>(
              stream: stream,
              builder: (context, snapshot) {
                if (!snapshot.hasData) return CircularProgressIndicator();
                return Text(
                  snapshot.data!.docs.length.toString(),
                  style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// Widget สำหรับแสดงการ์ดเมนู
class MenuCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const MenuCard({Key? key, required this.title, required this.subtitle, required this.icon, required this.onTap,}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: ListTile(
        leading: Icon(icon, size: 40, color: Theme.of(context).primaryColor),
        title: Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        onTap: onTap,
      ),
    );
  }
}