import 'package:flutter_test/flutter_test.dart';
import 'package:sustainable_living_app/core/services/app_bootstrap.dart';
import 'package:sustainable_living_app/features/settings/presentation/theme_controller.dart';

void main() {
  test('core providers are declared', () {
    expect(appBootstrapProvider, isNotNull);
    expect(themeControllerProvider, isNotNull);
  });
}
