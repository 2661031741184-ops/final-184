import 'package:final_test_184/models/question_model.dart';
import 'package:final_test_184/widgets/custom_button.dart'; // --- 3. Import CustomButton ---
import 'package:flutter/material.dart';

class ResultScreen extends StatelessWidget {
  final List<Question> questions;
  final Map<int, int> userAnswers;

  const ResultScreen({Key? key, required this.questions, required this.userAnswers}) : super(key: key);

  int _calculateScore() {
    int score = 0;
    for (int i = 0; i < questions.length; i++) {
      if (userAnswers[i] == questions[i].correctAnswerIndex) {
        score++;
      }
    }
    return score;
  }

  // --- 2. ฟังก์ชันสำหรับสร้างข้อความ Feedback ---
  String getFeedbackMessage(double percentage) {
    if (percentage >= 0.8) return "Excellent Work! 🎉";
    if (percentage >= 0.5) return "Good Job, Keep Practicing! 👍";
    return "Keep Trying, You'll Get It! 💪";
  }

  @override
  Widget build(BuildContext context) {
    final int score = _calculateScore();
    final int totalQuestions = questions.length;
    // คำนวณคะแนนเป็นเปอร์เซ็นต์ (0.0 ถึง 1.0)
    final double percentage = totalQuestions > 0 ? score / totalQuestions : 0;
    final String feedback = getFeedbackMessage(percentage);

    return Scaffold(
      appBar: AppBar(
        title: Text("Your Result"),
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch, // ทำให้ปุ่มกว้างเต็ม
          children: [
            Text(
              feedback,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 30),

            // --- 1. UI แสดงผลคะแนนแบบวงกลม ---
            SizedBox(
              height: 150,
              width: 150,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: percentage,
                    strokeWidth: 12,
                    backgroundColor: Colors.grey.shade300,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.indigo),
                  ),
                  Center(
                    child: Text(
                      "$score/$totalQuestions",
                      style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 40),

            // --- 3. ใช้ CustomButton ---
            CustomButton(
              text: "Back to Home",
              onPressed: () {
                Navigator.popUntil(context, (route) => route.isFirst);
              },
            ),
          ],
        ),
      ),
    );
  }
}