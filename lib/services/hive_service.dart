import 'package:hive_flutter/hive_flutter.dart';

class HiveService {
  HiveService._();

  static const settingsBoxName = 'settings';
  static const cacheBoxName = 'cache';

  static Future<void> initialize() async {
    await Hive.initFlutter();
    await Hive.openBox<dynamic>(settingsBoxName);
    await Hive.openBox<dynamic>(cacheBoxName);
  }

  static Box<dynamic> get settings => Hive.box<dynamic>(settingsBoxName);
  static Box<dynamic> get cache => Hive.box<dynamic>(cacheBoxName);
}
