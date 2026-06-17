import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/storage_service.dart';

class ThemeNotifier extends ChangeNotifier {
  ThemeMode _mode = ThemeMode.system;

  ThemeMode get mode => _mode;

  void setMode(ThemeMode mode) {
    _mode = mode;
    notifyListeners();
  }
}

extension StorageContext on BuildContext {
  StorageService get storage => read<StorageService>();
  ThemeNotifier get themeNotifier => read<ThemeNotifier>();
}
