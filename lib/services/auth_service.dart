import 'package:firebase_auth/firebase_auth.dart';

/// Service class to handle Firebase Authentication operations.
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Stream of user authentication state changes (logged in / logged out).
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Get current logged-in user.
  User? get currentUser => _auth.currentUser;

  /// Sign Up with Email and Password.
  Future<UserCredential?> signUp({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw e.message ?? 'An unknown error occurred during sign up.';
    }
  }

  /// Sign In with Email and Password.
  Future<UserCredential?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential userCredential =
          await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw e.message ?? 'An unknown error occurred during sign in.';
    }
  }

  /// Sign Out current user.
  Future<void> signOut() async {
    await _auth.signOut();
  }
}
