import 'package:cloud_firestore/cloud_firestore.dart';

class Quiz {
  final String id;
  final String title;
  final String description;

  Quiz({
    required this.id,
    required this.title,
    required this.description,
  });

  // Factory constructor สำหรับแปลง Firestore document มาเป็น Quiz object
  factory Quiz.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Quiz(
      id: doc.id,
      title: data['title'] ?? 'No Title',
      description: data['description'] ?? 'No Description',
    );
  }
}