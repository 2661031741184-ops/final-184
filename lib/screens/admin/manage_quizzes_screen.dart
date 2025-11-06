import 'package:final_test_184/screens/admin/add_edit_quiz_screen.dart';
import 'package:final_test_184/services/firestore_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ManageQuizzesScreen extends StatelessWidget {
  const ManageQuizzesScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final FirestoreService firestoreService = FirestoreService();

    void _showDeleteConfirmation(BuildContext context, String quizId, String quizTitle) {
      showDialog(
        context: context,
        builder: (BuildContext ctx) {
          return AlertDialog(
            title: Text('Confirm Deletion'),
            content: Text('Are you sure you want to delete the quiz "$quizTitle"? This action cannot be undone.'),
            actions: <Widget>[
              TextButton(
                child: Text('Cancel'),
                onPressed: () {
                  Navigator.of(ctx).pop();
                },
              ),
              TextButton(
                child: Text('Delete', style: TextStyle(color: Colors.red)),
                onPressed: () {
                  firestoreService.deleteQuiz(quizId);
                  Navigator.of(ctx).pop();
                },
              ),
            ],
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text("Manage Quizzes"),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: firestoreService.getQuizzes(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(child: Text("No quizzes found. Tap '+' to add one."));
          }

          var quizzes = snapshot.data!.docs;

          return ListView.builder(
            itemCount: quizzes.length,
            itemBuilder: (context, index) {
              var quiz = quizzes[index];
              var quizTitle = quiz['title'] ?? 'No Title';

              return Card(
                margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  title: Text(quizTitle),
                  subtitle: Text(quiz['description'] ?? ''),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // ปุ่มแก้ไข (Edit)
                      IconButton(
                        icon: Icon(Icons.edit, color: Colors.blue),
                        onPressed: () {
                          // **หมายเหตุ:** คุณจะต้องปรับปรุงหน้า AddEditQuizScreen
                          // เพื่อให้รับข้อมูล quiz ไปแก้ไขได้
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => AddEditQuizScreen(/* quiz: quiz */)),
                          );
                        },
                      ),
                      // ปุ่มลบ (Delete)
                      IconButton(
                        icon: Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          _showDeleteConfirmation(context, quiz.id, quizTitle);
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => AddEditQuizScreen()),
          );
        },
        child: Icon(Icons.add),
        tooltip: 'Add Quiz',
      ),
    );
  }
}