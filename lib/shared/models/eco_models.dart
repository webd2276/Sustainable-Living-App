import 'package:equatable/equatable.dart';

class SustainabilityMetric extends Equatable {
  const SustainabilityMetric({
    required this.label,
    required this.value,
    required this.unit,
    required this.delta,
  });

  final String label;
  final double value;
  final String unit;
  final double delta;

  @override
  List<Object?> get props => [label, value, unit, delta];
}

class EcoTip extends Equatable {
  const EcoTip({
    required this.title,
    required this.body,
    required this.category,
  });

  final String title;
  final String body;
  final String category;

  @override
  List<Object?> get props => [title, body, category];
}
