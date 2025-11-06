import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  //=========== User Management ===========

  /// Creates a new user document in the 'users' collection after registration.
  Future<void> createUser(String uid, String email) async {
    await _db.collection('users').doc(uid).set({
      'email': email,
      'role': 'user', // Default role for new users
    });
  }

  /// Fetches the role of a user from their UID.
  Future<String> getUserRole(String uid) async {
    try {
      DocumentSnapshot doc = await _db.collection('users').doc(uid).get();
      // Check if the document exists before trying to get data
      if (doc.exists) {
        return doc.get('role');
      }
      return 'user'; // Return 'user' if document doesn't exist
    } catch (e) {
      print("Error getting user role: $e");
      return 'user'; // Default to 'user' in case of an error
    }
  }

  /// Fetches a user's email from their UID (for the statistics screen).
  Future<String> getUserEmail(String uid) async {
    try {
      DocumentSnapshot doc = await _db.collection('users').doc(uid).get();
      return doc.get('email') ?? 'Unknown User';
    } catch (e) {
      return 'Unknown User';
    }
  }

  //=========== Quiz Management ===========

  /// Fetches all quizzes from the 'quizzes' collection.
  Stream<QuerySnapshot> getQuizzes() {
    return _db.collection('quizzes').orderBy('createdAt', descending: true).snapshots();
  }
  
  /// Fetches the title of a single quiz from its ID (for the statistics screen).
  Future<String> getQuizTitle(String quizId) async {
    try {
      DocumentSnapshot doc = await _db.collection('quizzes').doc(quizId).get();
      return doc.get('title') ?? 'Unknown Quiz';
    } catch (e) {
      return 'Unknown Quiz';
    }
  }

  /// Fetches all questions for a specific quiz.
  Future<QuerySnapshot> getQuestions(String quizId) {
    return _db.collection('quizzes').doc(quizId).collection('questions').get();
  }

  /// Adds a new quiz and its questions to the database.
  Future<void> addQuiz(Map<String, dynamic> quizData, List<Map<String, dynamic>> questions) async {
    DocumentReference quizDoc = await _db.collection('quizzes').add(quizData);
    
    // Use a batch write for efficiency
    WriteBatch batch = _db.batch();
    for (var question in questions) {
      var questionRef = quizDoc.collection('questions').doc(); // Create a new doc ref
      batch.set(questionRef, question);
    }
    await batch.commit();
  }
  
  /// Deletes a quiz document and all of its questions in a subcollection.
  Future<void> deleteQuiz(String quizId) async {
    WriteBatch batch = _db.batch();
    
    // 1. Get all questions in the subcollection
    QuerySnapshot questionSnapshot = await _db.collection('quizzes').doc(quizId).collection('questions').get();
    
    // 2. Add delete operations for each question to the batch
    for (DocumentSnapshot doc in questionSnapshot.docs) {
      batch.delete(doc.reference);
    }

    // 3. Add delete operation for the main quiz document
    batch.delete(_db.collection('quizzes').doc(quizId));

    // 4. Commit all operations at once
    await batch.commit();
  }

  //=========== Result Management ===========

  /// Saves a user's quiz result to the 'results' collection.
  Future<void> saveResult(Map<String, dynamic> resultData) async {
    await _db.collection('results').add(resultData);
  }

  /// Fetches all quiz results to be displayed on the statistics screen.
  Stream<QuerySnapshot> getResults() {
    return _db.collection('results').orderBy('timestamp', descending: true).snapshots();
  }
}