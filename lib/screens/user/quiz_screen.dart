// วางโค้ดชุดนี้ไว้บนสุดของไฟล์ lib/screens/user/quiz_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:final_test_184/models/question_model.dart';
import 'package:final_test_184/screens/user/result_screen.dart';
import 'package:final_test_184/services/firestore_service.dart';
import 'package:final_test_184/widgets/custom_button.dart';
import 'package:final_test_184/widgets/quiz_option.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class QuizScreen extends StatefulWidget {
  final String quizId;
  final String quizTitle;

  const QuizScreen({Key? key, required this.quizId, required this.quizTitle}) : super(key: key);

  @override
  _QuizScreenState createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  late Future<List<Question>> _questionsFuture;

  int _currentQuestionIndex = 0;
  Map<int, int> _userAnswers = {};

  @override
  void initState() {
    super.initState();
    _questionsFuture = _loadQuestions();
  }

  Future<List<Question>> _loadQuestions() async {
    QuerySnapshot snapshot = await _firestoreService.getQuestions(widget.quizId);
    return snapshot.docs.map((doc) => Question.fromFirestore(doc)).toList();
  }

  void _selectAnswer(int questionIndex, int optionIndex) {
    setState(() {
      _userAnswers[questionIndex] = optionIndex;
    });
  }

  // --- 1. อัปเดตฟังก์ชัน Submit Quiz ---
  void _submitQuiz(List<Question> questions) async {
    // คำนวณคะแนน
    int score = 0;
    for (int i = 0; i < questions.length; i++) {
      if (_userAnswers[i] == questions[i].correctAnswerIndex) {
        score++;
      }
    }

    // เตรียมข้อมูลสำหรับบันทึก
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      Map<String, dynamic> resultData = {
        'userId': user.uid,
        'quizId': widget.quizId,
        'score': score,
        'totalQuestions': questions.length,
        'timestamp': FieldValue.serverTimestamp(),
      };
      // บันทึกผลลง Firestore
      await _firestoreService.saveResult(resultData);
    }

    // ไปยังหน้าแสดงผล
    if (mounted) {
       Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ResultScreen(
            questions: questions,
            userAnswers: _userAnswers,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.quizTitle),
      ),
      body: FutureBuilder<List<Question>>(
        future: _questionsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text("No questions found for this quiz."));
          }

          var questions = snapshot.data!;
          var currentQuestion = questions[_currentQuestionIndex];

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Question ${_currentQuestionIndex + 1}/${questions.length}',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.grey.shade600),
                ),
                SizedBox(height: 12),
                Text(
                  currentQuestion.questionText,
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 24),

                // --- 2. เปลี่ยนมาใช้ QuizOption Widget ---
                ...List.generate(currentQuestion.options.length, (index) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: QuizOption(
                      optionText: currentQuestion.options[index],
                      isSelected: _userAnswers[_currentQuestionIndex] == index,
                      onTap: () => _selectAnswer(_currentQuestionIndex, index),
                    ),
                  );
                }),
                Spacer(),

                // --- 3. ปรับปรุงปุ่ม Next/Submit ---
                CustomButton(
                  text: _currentQuestionIndex < questions.length - 1 ? 'Next' : 'Submit',
                  onPressed: _userAnswers.containsKey(_currentQuestionIndex)
                      ? () { // ถ้าตอบแล้วถึงจะกดได้
                          if (_currentQuestionIndex < questions.length - 1) {
                            setState(() {
                              _currentQuestionIndex++;
                            });
                          } else {
                            _submitQuiz(questions);
                          }
                        }
                      : null, // ถ้ายังไม่ตอบ ปุ่มจะ disable
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}