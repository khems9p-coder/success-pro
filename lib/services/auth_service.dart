import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  AuthService._();

  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  static User? get currentUser => _auth.currentUser;

  static Future<void> logIn(String email, String password) {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// Creates the account, then saves the student's profile in Firestore.
  static Future<void> register({
    required String name,
    required String email,
    required String mobile,
    required String password,
    required String language,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user!;
    await user.updateDisplayName(name.trim());
    await _db.collection('users').doc(user.uid).set({
      'name': name.trim(),
      'email': email.trim(),
      'mobile': mobile.trim(),
      'language': language,
      'targetExams': <String>[],
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<void> sendPasswordReset(String email) {
    return _auth.sendPasswordResetEmail(email: email.trim());
  }

  static Future<void> logOut() => _auth.signOut();

  /// Turns a Firebase error into a word key from AppStrings.
  static String errorKey(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-credential':
        case 'wrong-password':
        case 'user-not-found':
          return 'err_login';
        case 'invalid-email':
          return 'err_email';
        case 'email-already-in-use':
          return 'err_email_in_use';
        case 'weak-password':
          return 'err_password';
        case 'network-request-failed':
          return 'err_network';
      }
    }
    return 'err_generic';
  }
}
