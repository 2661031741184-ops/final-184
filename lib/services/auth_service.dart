import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Stream for checking user login state
  Stream<User?> get user => _auth.authStateChanges();

  // Sign In function
  Future<User?> signIn(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(email: email, password: password);
      return result.user;
    } catch (e) {
      // Re-throw the exception to handle it in the UI
      rethrow;
    }
  }

  // Sign Up function
  Future<User?> signUp(String email, String password) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      return result.user;
    } catch (e) {
      rethrow;
    }
  }

  // Sign Out function
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // --- THIS IS THE MISSING FUNCTION --- ✅
  /// Changes the current user's password.
  Future<void> changePassword(String newPassword) async {
    User? user = _auth.currentUser;
    if (user != null) {
      // This Firebase function handles the password change
      await user.updatePassword(newPassword);
    } else {
      // This case should ideally not happen if the user is on the profile screen
      throw FirebaseAuthException(
        code: 'user-not-found',
        message: 'No user is currently signed in.'
      );
    }
  }
}