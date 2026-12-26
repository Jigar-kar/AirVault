// Only for the local demo project. Run with firebase.devices.json.
import 'package:air_vault/main.dart' show MyApp;
import 'package:air_vault/services/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: 'demo-only-key',
        appId: '1:123456789:web:abcdef123456',
        messagingSenderId: '123456789',
        projectId: 'demo-airvault',
      ),
    );
    final auth = FirebaseAuth.instance;
    await auth.useAuthEmulator('127.0.0.1', 19099, automaticHostMapping: false);
    final db = FirebaseFirestore.instance;
    db.useFirestoreEmulator('127.0.0.1', 18087, automaticHostMapping: false);
    final service = AuthService();
    await service.logout();
    const menus = {
      'customer': 'My orders',
      'admin': 'Customers',
      'warehouse_staff': 'Dispatch queue',
    };
    const labels = {
      'customer': 'Customer',
      'admin': 'Admin',
      'warehouse_staff': 'Warehouse Staff',
    };
    String? previous;
    for (final role in [...menus.keys, 'disabled']) {
      await service.login('$role@example.test', 'demo-only-123');
      runApp(MyApp(key: UniqueKey()));
      final title = role == 'disabled'
          ? 'This account is disabled. Contact support.'
          : '${labels[role]} dashboard';
      final visible = await waitForText(title);
      if (role == 'disabled') {
        if (auth.currentUser != null ||
            visible.any((t) => t.endsWith(' dashboard'))) {
          throw StateError('Disabled session remained');
        }
      } else {
        for (final entry in menus.entries) {
          if (visible.contains(entry.value) != (entry.key == role)) {
            throw StateError('Unexpected menu for $role');
          }
        }
        final uid = auth.currentUser!.uid;
        final profiles = db.collection('users');
        await denied(
          () => profiles.doc(uid).update({
            'role': role == 'admin' ? 'customer' : 'admin',
          }),
        );
        await denied(
          () => profiles
              .doc(previous ?? 'other')
              .get(const GetOptions(source: Source.server)),
        );
        previous = uid;
      }
      debugPrint('AIRVAULT_PASS $role');
      runApp(const SizedBox.shrink());
      await WidgetsBinding.instance.endOfFrame;
      await service.logout();
    }
    debugPrint('AIRVAULT_FINISHED');
  } catch (e) {
    debugPrint('AIRVAULT_FAIL $e');
  }
}

Future<void> denied(Future<void> Function() operation) async {
  try {
    await operation();
  } on FirebaseException catch (e) {
    if (e.code == 'permission-denied') return;
    rethrow;
  }
  throw StateError('Restricted operation succeeded');
}

Future<Set<String>> waitForText(String title) async {
  final texts = <String>{};
  void collect(Element node) {
    final w = node.widget;
    if (w is Text && w.data != null) texts.add(w.data!);
    node.visitChildren(collect);
  }

  for (var i = 0; i < 150; i++) {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    texts.clear();
    collect(WidgetsBinding.instance.rootElement!);
    if (texts.contains(title)) return texts;
  }
  throw StateError('Expected $title, found $texts');
}
