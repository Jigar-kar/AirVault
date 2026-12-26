import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_profile.dart';

class AuthFailure implements Exception {
  const AuthFailure(this.message, {this.retryable = false});
  final String message;
  final bool retryable;
  static const offline = AuthFailure(
    'Cannot reach Firebase. Check Wi-Fi or mobile data and try again.',
    retryable: true,
  );
}

class AuthService {
  FirebaseAuth get _auth => FirebaseAuth.instance;
  DocumentReference<Map<String, dynamic>> _profile(User user) =>
      FirebaseFirestore.instance.collection('users').doc(user.uid);

  Future<T> _run<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } on TimeoutException {
      throw AuthFailure.offline;
    } on FirebaseException catch (e) {
      if (const {
        'network-request-failed',
        'unavailable',
        'deadline-exceeded',
        'timeout',
      }.contains(e.code)) {
        throw AuthFailure.offline;
      }
      throw AuthFailure(switch (e.code) {
        'invalid-credential' ||
        'user-not-found' ||
        'wrong-password' => 'Email or password is incorrect.',
        'invalid-email' => 'Enter a valid email address.',
        'email-already-in-use' =>
          'This email is already registered. Try signing in.',
        'weak-password' => 'Choose a stronger password.',
        'user-disabled' => 'This account is disabled. Contact support.',
        'too-many-requests' => 'Too many attempts. Please try again later.',
        'operation-not-allowed' =>
          'Email sign-in is unavailable. Contact support.',
        'permission-denied' => 'Profile access denied. Contact support.',
        'user-token-expired' ||
        'invalid-user-token' => 'Your session expired. Sign in again.',
        _ => 'Account request failed (${e.code}). Please try again.',
      });
    }
  }

  Stream<void> accessChanges(UserProfile profile) {
    final user = _auth.currentUser;
    if (user == null) return Stream<void>.value(null);
    return _profile(user)
        .snapshots()
        .where((event) {
          if (event.metadata.isFromCache || event.metadata.hasPendingWrites) {
            return false;
          }
          final data = event.data();
          return data == null ||
              data['status'] != 'active' ||
              data['role'] != profile.role.key ||
              data['email'] != profile.email;
        })
        .map((_) {});
  }

  Future<UserProfile?> restoreSession() => _run(() async {
    final user = await _auth.authStateChanges().first.timeout(
      const Duration(seconds: 15),
    );
    if (user == null) return null;
    try {
      final snapshot = await _profile(user)
          .get(const GetOptions(source: Source.server))
          .timeout(const Duration(seconds: 15));
      final data = snapshot.data();
      if (data == null) {
        throw const AuthFailure('Account profile missing. Contact support.');
      }
      if (data['status'] == 'disabled') {
        throw const AuthFailure('This account is disabled. Contact support.');
      }
      if (data['status'] != 'active') {
        throw const AuthFailure('This account is inactive. Contact support.');
      }
      if (data['email'] != _auth.currentUser?.email ||
          data['registeredAt'] is! Timestamp) {
        throw const AuthFailure(
          'Account profile is incomplete. Contact support.',
        );
      }
      return UserProfile.fromJson({
        ...data,
        'registeredAt': (data['registeredAt'] as Timestamp).toDate(),
      });
    } on FirebaseAuthException catch (e) {
      if (const {
        'user-disabled',
        'user-not-found',
        'user-token-expired',
        'invalid-user-token',
      }.contains(e.code)) {
        await _auth.signOut();
      }
      rethrow;
    } on AuthFailure {
      await _auth.signOut();
      rethrow;
    } on FormatException {
      await _auth.signOut();
      throw const AuthFailure(
        'Unknown account role or profile. Contact support.',
      );
    }
  });

  Future<void> register(String name, String email, String password) =>
      _run(() async {
        if (name.trim().isEmpty || name.trim().length > 120) {
          throw const AuthFailure('Enter a name of 1 to 120 characters.');
        }
        final credential = await _auth.createUserWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
        final user = credential.user!;
        try {
          await _profile(user)
              .set({
                'name': name.trim(),
                'email': user.email!,
                'role': 'customer',
                'status': 'active',
                'registeredAt': FieldValue.serverTimestamp(),
              })
              .timeout(const Duration(seconds: 20));
        } on FirebaseException catch (e) {
          if (e.code == 'permission-denied' || e.code == 'invalid-argument') {
            try {
              await user.delete();
            } on FirebaseException {
              throw const AuthFailure(
                'Account created but profile setup failed. Contact support.',
              );
            }
          }
          rethrow;
        } finally {
          await _auth.signOut();
        }
      });

  Future<void> login(String email, String password) => _run(() async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  });

  Future<void> forgot(String email) => _run(() async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      if (e.code != 'user-not-found') rethrow;
    }
  });

  Future<void> logout() => _run(() => _auth.signOut());
}
