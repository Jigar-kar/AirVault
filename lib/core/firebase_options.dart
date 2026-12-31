import 'package:firebase_core/firebase_core.dart';

class FirebaseOptionsConfig {
  FirebaseOptionsConfig._();

  static const webOptions = FirebaseOptions(
    apiKey: 'AIzaSyC4WjaMtGJd3OyEYRN327YTOMre-ujMO-0',
    appId: '1:37860109667:web:f3455afcb4646f754f7756',
    messagingSenderId: '37860109667',
    projectId: 'airvault-spares-7b29e',
    authDomain: 'airvault-spares-7b29e.firebaseapp.com',
  );

  static const iosOptions = FirebaseOptions(
    apiKey: 'AIzaSyAiQoCY2DHINoXAt6W6zqKkrQLw34nEr_Y',
    appId: '1:37860109667:ios:9feef684716005db4f7756',
    messagingSenderId: '37860109667',
    projectId: 'airvault-spares-7b29e',
    iosBundleId: 'com.example.airVault',
  );

  static const androidOptions = FirebaseOptions(
    apiKey: 'AIzaSyDIowM3Ng12Ghb0gaXJFnNSrrT6VcX7uwY',
    appId: '1:37860109667:android:486992e3f81d087e4f7756',
    messagingSenderId: '37860109667',
    projectId: 'airvault-spares-7b29e',
  );
}
