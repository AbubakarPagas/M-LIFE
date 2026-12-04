// ─────────────────────────────────────────────────────────────────────────────
// auth_service.dart — Firebase Authentication (Google Sign-In only)
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:developer';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // ── Current user (null = guest) ───────────────────────────────────────────

  User? get currentUser => _auth.currentUser;

  bool get isSignedIn => currentUser != null;

  /// Stream of auth state changes. Null = guest / signed-out.
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ── Google Sign-In ────────────────────────────────────────────────────────

  /// Returns the signed-in [User] on success, or null if the user cancelled.
  /// Throws [FirebaseAuthException] on actual errors.
  Future<User?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleAccount = await _googleSignIn.signIn();

      // User cancelled the sign-in flow
      if (googleAccount == null) return null;

      final GoogleSignInAuthentication googleAuth =
          await googleAccount.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential =
          await _auth.signInWithCredential(credential);

      return userCredential.user;
    } on FirebaseAuthException {
      rethrow;
    } catch (e) {
      log('AuthService.signInWithGoogle error: $e');
      rethrow;
    }
  }

  // ── Sign Out ───────────────────────────────────────────────────────────────

  Future<void> signOut() async {
    try {
      await Future.wait([
        _auth.signOut(),
        _googleSignIn.signOut(),
      ]);
    } catch (e) {
      log('AuthService.signOut error: $e');
      rethrow;
    }
  }
}
