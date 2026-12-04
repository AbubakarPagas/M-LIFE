// ─────────────────────────────────────────────────────────────────────────────
// auth_controller.dart — GetX controller for Firebase Auth state
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/services/firebase/auth_service.dart';
import '../../../core/services/firebase/firestore_service.dart';
import '../../pages/profile/widgets/islamic_login_sheet.dart';

enum AuthStatus { loading, guest, authenticated }

class AuthController extends GetxController {
  static AuthController get instance =>
      GetInstance().putOrFind(() => AuthController());

  final AuthService _authService = AuthService.instance;
  final FirestoreService _firestoreService = FirestoreService.instance;

  // ── Reactive state ────────────────────────────────────────────────────────

  final Rx<User?> firebaseUser = Rx<User?>(null);
  final Rx<AuthStatus> status = AuthStatus.loading.obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  // ── Convenience getters ────────────────────────────────────────────────────

  bool get isGuest => status.value == AuthStatus.guest;
  bool get isAuthenticated => status.value == AuthStatus.authenticated;

  String get displayName =>
      firebaseUser.value?.displayName ?? '';

  String get email =>
      firebaseUser.value?.email ?? '';

  String? get photoURL =>
      firebaseUser.value?.photoURL;

  String get uid => firebaseUser.value?.uid ?? '';

  StreamSubscription<User?>? _authSubscription;

  // ── Lifecycle ──────────────────────────────────────────────────────────────

  @override
  void onInit() {
    super.onInit();
    _listenToAuthChanges();
  }

  @override
  void onClose() {
    _authSubscription?.cancel();
    super.onClose();
  }

  // ── Auth state listener ────────────────────────────────────────────────────

  void _listenToAuthChanges() {
    // Set guest immediately so the UI never hangs on "loading"
    // (handles the case where Firebase isn't configured yet)
    status.value = AuthStatus.guest;

    try {
      _authSubscription = _authService.authStateChanges.listen(
        (user) {
          firebaseUser.value = user;
          status.value =
              user == null ? AuthStatus.guest : AuthStatus.authenticated;
        },
        onError: (_) {
          // Firebase not configured — stay as guest
          status.value = AuthStatus.guest;
        },
      );
    } catch (_) {
      status.value = AuthStatus.guest;
    }
  }

  // ── Google Sign-In ─────────────────────────────────────────────────────────

  Future<bool> signInWithGoogle() async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final user = await _authService.signInWithGoogle();

      if (user == null) {
        isLoading.value = false;
        return false;
      }

      // Sync / create Firestore profile (best-effort — won't crash if offline)
      try {
        await _firestoreService.syncUserProfile(user);
      } catch (_) {}

      isLoading.value = false;
      return true;
    } on FirebaseAuthException catch (e) {
      errorMessage.value = _mapFirebaseError(e.code);
      isLoading.value = false;
      return false;
    } catch (e) {
      errorMessage.value = 'Sign-in failed. Please try again.';
      isLoading.value = false;
      return false;
    }
  }

  // ── Sign Out ───────────────────────────────────────────────────────────────

  Future<void> signOut() async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      await _authService.signOut();
    } catch (e) {
      errorMessage.value = 'Sign-out failed. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }

  // ── Update display name ────────────────────────────────────────────────────

  Future<bool> updateDisplayName(String newName) async {
    final user = firebaseUser.value;
    if (user == null) return false;

    try {
      await user.updateDisplayName(newName.trim());
      await user.reload();
      firebaseUser.value = FirebaseAuth.instance.currentUser;
      await _firestoreService.updateUserDisplayName(user.uid, newName);
      return true;
    } catch (e) {
      errorMessage.value = 'Could not update profile.';
      return false;
    }
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  /// Shows the Islamic login bottom sheet from any [BuildContext].
  /// Optionally runs [onSuccess] after a successful sign-in.
  static void showLoginSheet(
    BuildContext context, {
    VoidCallback? onSuccess,
  }) {
    IslamicLoginSheet.show(context, onSuccess: onSuccess);
  }

  String _mapFirebaseError(String code) {
    switch (code) {
      case 'account-exists-with-different-credential':
        return 'An account already exists with a different sign-in method.';
      case 'invalid-credential':
        return 'The credential is invalid or has expired.';
      case 'operation-not-allowed':
        return 'Google sign-in is not enabled. Please contact support.';
      case 'user-disabled':
        return 'This account has been disabled. Please contact support.';
      case 'user-not-found':
        return 'No account found. Please sign in again.';
      case 'network-request-failed':
        return 'Network error. Please check your connection.';
      default:
        return 'Authentication failed. Please try again.';
    }
  }
}
