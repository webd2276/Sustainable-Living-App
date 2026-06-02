import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/app_bootstrap.dart';

final themeControllerProvider = NotifierProvider<ThemeController, ThemeMode>(
  ThemeController.new,
);

class ThemeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    return _readThemeMode(ref.watch(appBootstrapProvider).settingsBox);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    await ref
        .read(appBootstrapProvider)
        .settingsBox
        .put('theme_mode', mode.name);
  }

  static ThemeMode _readThemeMode(dynamic box) {
    final raw = box.get('theme_mode') as String?;
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == raw,
      orElse: () => ThemeMode.system,
    );
  }
}
