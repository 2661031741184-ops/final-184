import 'package:cloud_firestore/cloud_firestore.dart';

class QuizResult {
  final String userId;
  final String quizId;
  final int score;
  final int totalQuestions;
  final Timestamp timestamp;

  QuizResult({
    required this.userId,
    required this.quizId,
    required this.score,
    required this.totalQuestions,
    required this.timestamp,
  });

  // Factory constructor สำหรับแปลง Firestore document มาเป็น QuizResult object
  factory QuizResult.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return QuizResult(
      userId: data['userId'] ?? '',
      quizId: data['quizId'] ?? '',
      score: data['score'] ?? 0,
      totalQuestions: data['totalQuestions'] ?? 0,
      timestamp: data['timestamp'] ?? Timestamp.now(),
    );
  }
}