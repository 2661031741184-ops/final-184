import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:final_test_184/services/firestore_service.dart';
import 'package:flutter/material.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final FirestoreService _firestore = FirestoreService();

    return Scaffold(
      appBar: AppBar(title: Text("Statistics")),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore.getResults(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(child: Text("No results found."));
          }

          var results = snapshot.data!.docs;

          return ListView.builder(
            itemCount: results.length,
            itemBuilder: (context, index) {
              var result = results[index];
              
              // ดึงข้อมูล User และ Quiz เพิ่มเติมเพื่อแสดงผล
              return FutureBuilder(
                future: Future.wait([
                  _firestore.getUserEmail(result['userId']),
                  _firestore.getQuizTitle(result['quizId']),
                ]),
                builder: (context, AsyncSnapshot<List<String>> detailsSnapshot) {
                  if (!detailsSnapshot.hasData) {
                    return ListTile(title: Text("Loading..."));
                  }
                  
                  String userEmail = detailsSnapshot.data![0];
                  String quizTitle = detailsSnapshot.data![1];

                  return Card(
                    margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: ListTile(
                      title: Text(userEmail, style: TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text("Quiz: $quizTitle"),
                      trailing: Text(
                        "${result['score']} / ${result['totalQuestions']}",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}