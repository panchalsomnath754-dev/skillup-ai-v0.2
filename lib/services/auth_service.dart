import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  static FirebaseAuth get _auth => FirebaseAuth.instance;

  static User? get user => _auth.currentUser;
  static Stream<User?> get changes => _auth.authStateChanges();

  static Future<UserCredential> signIn(String email, String password) {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  static Future<UserCredential> signUp(String email, String password) {
    return _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// Lets a student start without a password. They can link an account later.
  static Future<UserCredential> signInAsGuest() {
    return _auth.signInAnonymously();
  }

  static Future<void> signOut() => _auth.signOut();

  static String message(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-email':
          return 'That email address does not look right.';
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return 'Email or password is wrong.';
        case 'email-already-in-use':
          return 'That email is already registered. Try signing in.';
        case 'weak-password':
          return 'Use a password with at least 6 characters.';
        case 'network-request-failed':
          return 'No internet connection. Check your network.';
        case 'operation-not-allowed':
          return 'This sign-in method is not enabled in your Firebase console.';
        default:
          return error.message ?? 'Something went wrong (${error.code}).';
      }
    }
    return error.toString();
  }
}
