import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import 'firebase_options.dart';

Future<void> initializeFirebase() async {
  final options = kIsWeb
      ? webOptions
      : switch (defaultTargetPlatform) {
          TargetPlatform.android => androidOptions,
          TargetPlatform.iOS => iosOptions,
          _ => throw UnsupportedError('Use AirVault on Android, iOS or web.'),
        };
  await Firebase.initializeApp(options: options);
}
