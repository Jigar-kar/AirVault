import 'package:firebase_core/firebase_core.dart';

import '../models/app_user.dart';
import 'hive_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Firebase-ready authentication boundary.
/// Replace the demo methods with FirebaseAuth/Firestore calls after adding
/// google-services.json and Firebase initialization to the project.
class AuthService {
  AppUser? _currentUser;

  AppUser? get currentUser => _currentUser;
  bool get firebaseReady => Firebase.apps.isNotEmpty;

  Future<AppUser> _fromFirebase(User user) async {
    final snapshot = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
    final data = snapshot.data() ?? <String, dynamic>{};
    final role = UserRole.values.firstWhere((value) => value.name == data['role'], orElse: () => UserRole.customer);
    final status = data['accountStatus'] == 'disabled' ? AccountStatus.disabled : AccountStatus.active;
    if (status == AccountStatus.disabled) throw const AuthException('This account has been disabled.');
    final result = AppUser(id: user.uid, name: (data['name'] as String?) ?? user.displayName ?? 'User', email: user.email ?? '', role: role, status: status, registrationDate: (data['registrationDate'] as Timestamp?)?.toDate(), phone: (data['phone'] as String?) ?? '', contactInformation: (data['contactInformation'] as String?) ?? '');
    _currentUser = result;
    await _saveSession(result);
    return result;
  }

  Future<AppUser?> restoreSession() async {
    if (firebaseReady && FirebaseAuth.instance.currentUser != null) {
      return _fromFirebase(FirebaseAuth.instance.currentUser!);
    }
    final data = HiveService.settings.get('session_user');
    if (data is! Map) return null;
    final role = UserRole.values.firstWhere((value) => value.name == data['role'], orElse: () => UserRole.customer);
    _currentUser = AppUser(id: data['id'] as String, name: data['name'] as String, email: data['email'] as String, role: role, phone: (data['phone'] as String?) ?? '', contactInformation: (data['contactInformation'] as String?) ?? '');
    return _currentUser;
  }

  Future<void> _saveSession(AppUser user) async {
    await HiveService.settings.put('session_user', {'id': user.id, 'name': user.name, 'email': user.email, 'role': user.role.name, 'phone': user.phone, 'contactInformation': user.contactInformation});
  }

  Future<AppUser> signIn(String email, String password) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final normalized = email.trim().toLowerCase();
    if (firebaseReady) {
      try {
        final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(email: normalized, password: password);
        return _fromFirebase(credential.user!);
      } on FirebaseAuthException catch (e) {
        throw AuthException(_firebaseMessage(e));
      } on FirebaseException catch (e) {
        throw AuthException(_firestoreMessage(e));
      }
    }
    final users = <String, AppUser>{
      'admin@airvault.demo': const AppUser(
        id: 'admin-1', name: 'Aarav Admin', email: 'admin@airvault.demo', role: UserRole.admin,
      ),
      'warehouse@airvault.demo': const AppUser(
        id: 'warehouse-1', name: 'Warehouse Staff', email: 'warehouse@airvault.demo', role: UserRole.warehouseStaff,
      ),
      'customer@airvault.demo': const AppUser(
        id: 'customer-1', name: 'Demo Customer', email: 'customer@airvault.demo', role: UserRole.customer,
      ),
    };
    if (password.length < 6) throw const AuthException('Password must be at least 6 characters.');
    final user = users[normalized];
    if (user == null) throw const AuthException('Invalid email or password.');
    _currentUser = user;
    await _saveSession(user);
    return user;
  }

  Future<AppUser> registerCustomer(String name, String email, String password) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (name.trim().isEmpty) throw const AuthException('Name is required.');
    if (!email.contains('@')) throw const AuthException('Enter a valid email address.');
    if (password.length < 6) throw const AuthException('Password must be at least 6 characters.');
    if (firebaseReady) {
      try {
        final credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(email: email.trim().toLowerCase(), password: password);
        final user = credential.user!;
        await user.updateDisplayName(name.trim());
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'name': name.trim(), 'email': email.trim().toLowerCase(), 'role': UserRole.customer.name,
          'accountStatus': AccountStatus.active.name, 'registrationDate': FieldValue.serverTimestamp(),
        });
        return _fromFirebase(user);
      } on FirebaseAuthException catch (e) {
        throw AuthException(_firebaseMessage(e));
      } on FirebaseException catch (e) {
        throw AuthException(_firestoreMessage(e));
      }
    }
    _currentUser = AppUser(
      id: 'customer-${DateTime.now().millisecondsSinceEpoch}', name: name.trim(),
      email: email.trim().toLowerCase(), role: UserRole.customer,
      registrationDate: DateTime.now(),
    );
    await _saveSession(_currentUser!);
    return _currentUser!;
  }

  Future<void> sendPasswordReset(String email) async {
    if (!email.contains('@')) throw const AuthException('Enter a valid email address.');
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (firebaseReady) {
      try { await FirebaseAuth.instance.sendPasswordResetEmail(email: email.trim().toLowerCase()); }
      on FirebaseAuthException catch (e) { throw AuthException(_firebaseMessage(e)); }
      on FirebaseException catch (e) { throw AuthException(_firestoreMessage(e)); }
    }
  }

  Future<void> signOut() async {
    if (firebaseReady) await FirebaseAuth.instance.signOut();
    _currentUser = null;
    await HiveService.settings.delete('session_user');
  }

  Future<void> onboardWarehouseStaff(String email) async {
    if (!firebaseReady) throw const AuthException('Staff onboarding requires Firebase.');
    final query = await FirebaseFirestore.instance.collection('users').where('email', isEqualTo: email.trim().toLowerCase()).limit(1).get();
    if (query.docs.isEmpty) throw const AuthException('No existing authenticated account was found for this email.');
    final account = query.docs.first.data();
    if (account['email'] == 'admin@airvault.demo') throw const AuthException('The initial admin account is protected.');
    await query.docs.first.reference.update({'role': UserRole.warehouseStaff.name, 'accountStatus': AccountStatus.active.name});
  }

  Future<void> updateProfile({required String name, required String phone, required String contactInformation}) async {
    if (_currentUser == null) throw const AuthException('Your session has expired. Please log in again.');
    if (name.trim().isEmpty) throw const AuthException('Name is required.');
    if (firebaseReady) {
      try {
        await FirebaseFirestore.instance.collection('users').doc(_currentUser!.id).update({'name': name.trim(), 'phone': phone.trim(), 'contactInformation': contactInformation.trim()});
      } on FirebaseException catch (error) { throw AuthException(error.message ?? 'Unable to update profile.'); }
    }
    _currentUser = AppUser(id: _currentUser!.id, name: name.trim(), email: _currentUser!.email, role: _currentUser!.role, status: _currentUser!.status, registrationDate: _currentUser!.registrationDate, phone: phone.trim(), contactInformation: contactInformation.trim());
    await _saveSession(_currentUser!);
  }

  String _firebaseMessage(FirebaseAuthException error) => switch (error.code) {
    'user-not-found' || 'wrong-password' || 'invalid-credential' => 'Invalid email or password.',
    'email-already-in-use' => 'An account already exists for this email.',
    'network-request-failed' => 'Network error. Check your connection and try again.',
    'user-disabled' => 'This account has been disabled.',
    _ => error.message ?? 'Authentication failed. Please try again.',
  };

  String _firestoreMessage(FirebaseException error) => switch (error.code) {
    'network-request-failed' || 'unavailable' => 'Network error. Check your connection and try again.',
    'permission-denied' => 'You do not have permission to access this account.',
    _ => error.message ?? 'A service error occurred. Please try again.',
  };
}

class AuthException implements Exception {
  const AuthException(this.message);
  final String message;
}
