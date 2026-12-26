import 'dart:async';
import 'package:air_vault/services/auth_service.dart';

import 'package:air_vault/core/app_config.dart';
import 'package:air_vault/main.dart';
import 'package:air_vault/models/health_report.dart';
import 'package:air_vault/models/user_profile.dart';
import 'package:flutter/material.dart';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('rejects malformed or incomplete Firebase profiles safely', () {
    final malformed = <Object?>[
      null,
      {'name': 'A', 'email': 'a@example.test', 'role': 'customer'},
      {
        'name': '',
        'email': 'a@example.test',
        'role': 'customer',
        'status': 'active',
        'registeredAt': DateTime.utc(2026),
      },
      {
        'name': 'A',
        'email': 'a@example.test',
        'role': 'unknown',
        'status': 'active',
        'registeredAt': DateTime.utc(2026),
      },
      {
        'name': 'A',
        'email': 'a@example.test',
        'role': 'customer',
        'status': 42,
        'registeredAt': DateTime.utc(2026),
      },
    ];
    for (final data in malformed) {
      expect(() => UserProfile.fromJson(data), throwsFormatException);
    }
  });
  for (final size in const [
    Size(375, 812),
    Size(812, 375),
    Size(430, 932),
    Size(768, 1024),
    Size(1024, 768),
    Size(1440, 900),
  ]) {
    testWidgets('responsive account and warehouse screens at $size', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      tester.platformDispatcher.textScaleFactorTestValue = size.width == 375
          ? 1.4
          : 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(MyApp(auth: TestAuth(false)));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Sign up'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign up'));
      await tester.pumpAndSettle();
      expect(find.text('Full name'), findsOneWidget);
      await tester.ensureVisible(find.text('Create account'));
      await tester.pumpAndSettle();
      expect(find.text('Create account').hitTestable(), findsOneWidget);
      await tester.pumpWidget(
        MyApp(key: UniqueKey(), auth: TestAuth(true, UserRole.warehouse)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Warehouse Staff dashboard'), findsOneWidget);
      await tester.ensureVisible(find.text('My profile'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('My profile'));
      await tester.pumpAndSettle();
      expect(find.text('Account role'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets('compact login keeps fields reachable with keyboard open', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 640);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpWidget(MyApp(auth: TestAuth(false)));
    await tester.pumpAndSettle();
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Sign up'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'invalid');
    tester.view.viewInsets = const FakeViewPadding(bottom: 280);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Sign in'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('offline verification retries without exposing a dashboard', (
    tester,
  ) async {
    final auth = ControlledAuth()..offline = true;
    await tester.pumpWidget(MyApp(auth: auth));
    await tester.pumpAndSettle();
    expect(find.text(AuthFailure.offline.message), findsOneWidget);
    expect(find.text('Admin dashboard'), findsNothing);
    auth.offline = false;
    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Admin dashboard'), findsOneWidget);
    await tester.tap(find.text('My profile'));
    await tester.pumpAndSettle();
    auth.disabled = true;
    auth.changes.add(null);
    await tester.pump();
    await tester.pumpAndSettle();
    expect(
      find.text('This account is disabled. Contact support.'),
      findsOneWidget,
    );
    expect(find.text('Customers'), findsNothing);
    expect(Navigator.canPop(tester.element(find.text('Sign in'))), isFalse);
    await auth.changes.close();
  });

  testWidgets(
    'pending sign-in prevents duplicates and enables retry on failure',
    (tester) async {
      final auth = ControlledAuth()..active = false;
      await tester.pumpWidget(MyApp(auth: auth));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField).first,
        'customer@example.test',
      );
      await tester.enterText(find.byType(TextFormField).last, 'wrong-password');
      await tester.tap(find.text('Sign in'));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(
        tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed,
        isNull,
      );
      auth.pending.completeError(AuthFailure.offline);
      await tester.pumpAndSettle();
      expect(find.text(AuthFailure.offline.message), findsOneWidget);
      expect(find.text('Sign in'), findsOneWidget);
      await auth.changes.close();
    },
  );
  test('unrecognized roles cannot open a dashboard', () {
    expect(
      () => UserProfile.fromJson({
        'name': 'Test',
        'email': 'test@example.org',
        'role': 'unknown',
        'status': 'active',
        'registeredAt': DateTime.utc(2026),
      }),
      throwsFormatException,
    );
  });
  test('customer profile retains registration date and status', () {
    final date = DateTime.utc(2026, 2, 5);
    final profile = UserProfile.fromJson({
      'name': 'Customer',
      'email': 'customer@example.org',
      'role': 'customer',
      'status': 'active',
      'registeredAt': date,
    });
    expect(profile.role, UserRole.customer);
    expect(profile.status, 'active');
    expect(profile.registeredAt, date);
  });
  for (final role in UserRole.values) {
    testWidgets('restores ${role.label} menu and profile', (tester) async {
      await tester.pumpWidget(MyApp(auth: TestAuth(true, role)));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('${role.label} dashboard'), findsOneWidget);
      final entries = {
        UserRole.admin: 'Customers',
        UserRole.customer: 'My orders',
        UserRole.warehouse: 'Dispatch queue',
      };
      for (final entry in entries.entries) {
        expect(
          find.text(entry.value),
          entry.key == role ? findsOneWidget : findsNothing,
        );
      }
      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(Drawer),
          matching: find.text('My profile'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(role.label), findsOneWidget);
      expect(find.text('test@example.org'), findsOneWidget);
    });
  }
  test('rejects HTML returned in place of health JSON', () {
    expect(
      () => HealthReport.fromResponse(200, '<html>'),
      throwsFormatException,
    );
  });

  testWidgets('opens connection details and returns to the same result', (
    tester,
  ) async {
    await tester.pumpWidget(
      MyApp(
        auth: TestAuth(true),
        checkHealth: () async => HealthReport.fromResponse(200, {
          'status': 'ok',
          'service': 'Test API',
        }),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Service status'));
    await tester.pumpAndSettle();
    expect(find.text('Healthy (200)'), findsOneWidget);
    await tester.tap(find.text('Connection details'));
    await tester.pumpAndSettle();
    expect(find.text('${AppConfig.apiBaseUrl}/api/v1/health'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Test API'), findsOneWidget);
  });

  testWidgets('disables retry while checking and recovers from failure', (
    tester,
  ) async {
    final pending = Completer<HealthReport>();
    var attempts = 0;
    await tester.pumpWidget(
      MyApp(
        auth: TestAuth(true),
        checkHealth: () => ++attempts == 1
            ? pending.future
            : Future.value(const HealthReport(200, 'API')),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Service status'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(
      tester
          .widget<ElevatedButton>(
            find.byWidgetPredicate((w) => w is ElevatedButton),
          )
          .onPressed,
      isNull,
    );
    pending.completeError(const FormatException());
    await tester.pumpAndSettle();
    expect(find.text('Unexpected health response'), findsOneWidget);
    await tester.tap(find.text('Check Again'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Healthy (200)'), findsOneWidget);
  });
  testWidgets('customer account flow and validation', (tester) async {
    tester.view.physicalSize = const Size(900, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    Future<void> tap(String text) async {
      await tester.tap(find.text(text));
      await tester.pumpAndSettle();
    }

    Future<void> enter(int i, String value) =>
        tester.enterText(find.byType(TextFormField).at(i), value);
    await tester.pumpWidget(
      MyApp(
        auth: TestAuth(false),
        checkHealth: () async => const HealthReport(200, 'API'),
      ),
    );
    expect(find.text('AirVault'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    await tap('Sign in');
    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
    await tap('Forgot password?');
    await enter(0, 'bad');
    await tap('Send reset link');
    expect(find.text('Enter a valid email address'), findsOneWidget);
    await enter(0, 'test@example.org');
    await tap('Send reset link');
    expect(find.text('Email unavailable'), findsOneWidget);
    await tap('Back to sign in');
    await tap('Sign up');
    await tap('Create account');
    expect(find.text('Full name is required'), findsOneWidget);
    await enter(0, 'Test');
    await enter(1, 'test@example.org');
    await enter(2, 'short');
    await enter(3, 'different');
    await tap('Create account');
    expect(find.text('Passwords do not match'), findsOneWidget);
    expect(find.text('Use at least 8 characters'), findsOneWidget);
    await enter(2, 'test-password');
    await enter(3, 'test-password');
    await tap('Create account');
    await enter(0, 'test@example.org');
    await enter(1, 'wrong');
    await tap('Sign in');
    expect(find.text('Incorrect credentials'), findsOneWidget);
    await enter(1, 'test-password');
    await tap('Sign in');
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Customer dashboard'), findsOneWidget);
    await tester.tap(find.byTooltip('Log out'));
    await tester.pumpAndSettle();
    await tap('Log out');
    expect(find.text('Sign in'), findsOneWidget);
    expect(Navigator.canPop(tester.element(find.text('Sign in'))), isFalse);
  });
}

class ControlledAuth extends TestAuth {
  ControlledAuth() : super(true, UserRole.admin);
  final pending = Completer<void>();
  final changes = StreamController<void>.broadcast();
  bool offline = false;
  bool disabled = false;
  @override
  Stream<void> accessChanges(UserProfile profile) => changes.stream;
  @override
  Future<void> login(String email, String password) => pending.future;
  @override
  Future<UserProfile?> restoreSession() async {
    if (offline) throw AuthFailure.offline;
    if (disabled) {
      throw const AuthFailure('This account is disabled. Contact support.');
    }
    return super.restoreSession();
  }
}

class TestAuth extends AuthService {
  @override
  Stream<void> accessChanges(UserProfile profile) => const Stream.empty();
  TestAuth(this.active, [this.role = UserRole.customer]);
  final UserRole role;
  bool active;
  String? registered;
  @override
  Future<UserProfile?> restoreSession() async =>
      active ? UserProfile('Test', 'test@example.org', role) : null;
  @override
  Future<void> register(String name, String email, String password) async {
    registered = email;
  }

  @override
  Future<void> login(String email, String password) async {
    if (email != registered || password != 'test-password') {
      throw const AuthFailure('Incorrect credentials');
    }
    active = true;
  }

  @override
  Future<void> forgot(String email) async =>
      throw const AuthFailure('Email unavailable');
  @override
  Future<void> logout() async {
    active = false;
  }
}
