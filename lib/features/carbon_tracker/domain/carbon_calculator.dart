import 'carbon_entry.dart';

class CarbonFactors {
  const CarbonFactors({
    this.carKm = 0.192,
    this.publicTransitKm = 0.041,
    this.electricityKwh = 0.386,
    this.waterLiter = 0.000298,
    this.flightKm = 0.156,
    this.fuelLiter = 2.31,
    this.plantMeal = 0.7,
    this.mixedMeal = 2.5,
    this.shoppingUsd = 0.45,
  });

  final double carKm;
  final double publicTransitKm;
  final double electricityKwh;
  final double waterLiter;
  final double flightKm;
  final double fuelLiter;
  final double plantMeal;
  final double mixedMeal;
  final double shoppingUsd;
}

class CarbonCalculator {
  const CarbonCalculator({this.factors = const CarbonFactors()});

  final CarbonFactors factors;

  double calculateKgCo2e({
    required CarbonCategory category,
    required double amount,
    String? subtype,
  }) {
    final factor = switch (category) {
      CarbonCategory.transport =>
        subtype == 'public_transit' ? factors.publicTransitKm : factors.carKm,
      CarbonCategory.electricity => factors.electricityKwh,
      CarbonCategory.water => factors.waterLiter,
      CarbonCategory.flights => factors.flightKm,
      CarbonCategory.fuel => factors.fuelLiter,
      CarbonCategory.food =>
        subtype == 'plant_based' ? factors.plantMeal : factors.mixedMeal,
      CarbonCategory.shopping => factors.shoppingUsd,
    };
    return double.parse((amount * factor).toStringAsFixed(2));
  }

  String unitFor(CarbonCategory category) {
    return switch (category) {
      CarbonCategory.transport => 'km',
      CarbonCategory.electricity => 'kWh',
      CarbonCategory.water => 'L',
      CarbonCategory.flights => 'km',
      CarbonCategory.fuel => 'L',
      CarbonCategory.food => 'meals',
      CarbonCategory.shopping => 'USD',
    };
  }
}
