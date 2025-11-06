import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:final_test_184/services/firestore_service.dart';
import 'package:flutter/material.dart';

// Model remains the same
class QuestionEditor {
  TextEditingController questionController = TextEditingController();
  List<TextEditingController> optionControllers = List.generate(4, (_) => TextEditingController());
  int correctOptionIndex = 0;
}

class AddEditQuizScreen extends StatefulWidget {
  // To implement "Edit", you would pass the quiz document here
  // final DocumentSnapshot? quiz;
  const AddEditQuizScreen({Key? key /*, this.quiz */}) : super(key: key);

  @override
  _AddEditQuizScreenState createState() => _AddEditQuizScreenState();
}

class _AddEditQuizScreenState extends State<AddEditQuizScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  List<QuestionEditor> _questionEditors = [QuestionEditor()];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // if (widget.quiz != null) {
    //   // Logic to load existing quiz data would go here
    // }
  }

  void _addQuestion() {
    setState(() {
      _questionEditors.add(QuestionEditor());
    });
  }

  // --- 2. UX Improvement: Confirmation Dialog ---
  void _removeQuestion(int index) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text("Confirm Deletion"),
        content: Text("Are you sure you want to remove this question?"),
        actions: [
          TextButton(child: Text("Cancel"), onPressed: () => Navigator.of(ctx).pop()),
          TextButton(
            child: Text("Remove", style: TextStyle(color: Colors.red)),
            onPressed: () {
              setState(() {
                _questionEditors.removeAt(index);
              });
              Navigator.of(ctx).pop();
            },
          ),
        ],
      ),
    );
  }

  // --- 3. Robust Saving Logic ---
  Future<void> _saveQuiz() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() { _isLoading = true; });

    try {
      Map<String, dynamic> quizData = {
        'title': _titleController.text,
        'description': _descriptionController.text,
        'createdAt': FieldValue.serverTimestamp(),
      };

      List<Map<String, dynamic>> questions = _questionEditors.map((editor) {
        return {
          'questionText': editor.questionController.text,
          'options': editor.optionControllers.map((c) => c.text).toList(),
          'correctAnswerIndex': editor.correctOptionIndex,
        };
      }).toList();
      
      // Here you would check if it's edit mode or add mode
      await FirestoreService().addQuiz(quizData, questions);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Quiz saved successfully!"), backgroundColor: Colors.green),
      );
      Navigator.pop(context);

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to save quiz: $e"), backgroundColor: Colors.red),
      );
    } finally {
      if(mounted) {
        setState(() { _isLoading = false; });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Add Quiz"), // Dynamically change to "Edit Quiz" if in edit mode
        actions: [
          IconButton(
            icon: Icon(Icons.save),
            onPressed: _isLoading ? null : _saveQuiz,
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: EdgeInsets.all(16),
                children: [
                  Text("Quiz Details", style: Theme.of(context).textTheme.headlineMedium),
                  SizedBox(height: 16),
                  TextFormField(
                    controller: _titleController,
                    decoration: InputDecoration(labelText: "Title", border: OutlineInputBorder()),
                    validator: (val) => val!.trim().isEmpty ? "Enter a title" : null,
                  ),
                  SizedBox(height: 16),
                  TextFormField(
                    controller: _descriptionController,
                    decoration: InputDecoration(labelText: "Description", border: OutlineInputBorder()),
                    validator: (val) => val!.trim().isEmpty ? "Enter a description" : null,
                  ),
                  Divider(height: 40),

                  ..._buildQuestionFields(),

                  SizedBox(height: 20),
                  // --- 1. UI Improvement: Button Style ---
                  OutlinedButton.icon(
                    icon: Icon(Icons.add),
                    label: Text("Add Question"),
                    onPressed: _addQuestion,
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  List<Widget> _buildQuestionFields() {
    return List.generate(_questionEditors.length, (i) {
      return Card(
        elevation: 2,
        margin: EdgeInsets.only(bottom: 24),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Question ${i + 1}", style: Theme.of(context).textTheme.titleLarge),
                  if (_questionEditors.length > 1)
                    IconButton(
                      icon: Icon(Icons.delete_outline, color: Colors.red.shade700),
                      onPressed: () => _removeQuestion(i),
                    )
                ],
              ),
              SizedBox(height: 12),
              TextFormField(
                controller: _questionEditors[i].questionController,
                decoration: InputDecoration(labelText: "Question Text", border: OutlineInputBorder()),
                validator: (val) => val!.trim().isEmpty ? "Enter question text" : null,
              ),
              SizedBox(height: 16),
              Text("Options (select the correct one):", style: Theme.of(context).textTheme.titleSmall),
              ...List.generate(4, (optIndex) {
                return RadioListTile(
                  title: TextFormField(
                    controller: _questionEditors[i].optionControllers[optIndex],
                    decoration: InputDecoration(hintText: "Option ${optIndex + 1}"),
                    validator: (val) => val!.trim().isEmpty ? "Enter option text" : null,
                  ),
                  value: optIndex,
                  groupValue: _questionEditors[i].correctOptionIndex,
                  onChanged: (int? value) {
                    setState(() {
                      _questionEditors[i].correctOptionIndex = value!;
                    });
                  },
                );
              }),
            ],
          ),
        ),
      );
    });
  }
}