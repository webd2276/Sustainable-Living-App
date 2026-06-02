import 'package:flutter_test/flutter_test.dart';
import 'package:sustainable_living_app/features/carbon_tracker/domain/carbon_calculator.dart';
import 'package:sustainable_living_app/features/carbon_tracker/domain/carbon_entry.dart';

void main() {
  group('CarbonCalculator', () {
    test('calculates transport emissions with default car factor', () {
      const calculator = CarbonCalculator();

      final result = calculator.calculateKgCo2e(
        category: CarbonCategory.transport,
        amount: 100,
      );

      expect(result, 19.2);
    });

    test('supports plant based meal factor', () {
      const calculator = CarbonCalculator();

      final result = calculator.calculateKgCo2e(
        category: CarbonCategory.food,
        amount: 3,
        subtype: 'plant_based',
      );

      expect(result, 2.1);
    });
  });
}
