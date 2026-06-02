import 'package:equatable/equatable.dart';

enum CarbonCategory {
  transport,
  electricity,
  water,
  flights,
  fuel,
  food,
  shopping,
}

class CarbonEntry extends Equatable {
  const CarbonEntry({
    required this.id,
    required this.category,
    required this.amount,
    required this.unit,
    required this.kgCo2e,
    required this.recordedAt,
    this.note,
  });

  final String id;
  final CarbonCategory category;
  final double amount;
  final String unit;
  final double kgCo2e;
  final DateTime recordedAt;
  final String? note;

  Map<String, Object?> toJson() => {
    'id': id,
    'category': category.name,
    'amount': amount,
    'unit': unit,
    'kgCo2e': kgCo2e,
    'recordedAt': recordedAt.toIso8601String(),
    'note': note,
  };

  factory CarbonEntry.fromJson(Map<dynamic, dynamic> json) {
    return CarbonEntry(
      id: json['id'] as String,
      category: CarbonCategory.values.byName(json['category'] as String),
      amount: (json['amount'] as num).toDouble(),
      unit: json['unit'] as String,
      kgCo2e: (json['kgCo2e'] as num).toDouble(),
      recordedAt: DateTime.parse(json['recordedAt'] as String),
      note: json['note'] as String?,
    );
  }

  @override
  List<Object?> get props => [
    id,
    category,
    amount,
    unit,
    kgCo2e,
    recordedAt,
    note,
  ];
}

class CarbonSummary extends Equatable {
  const CarbonSummary({
    required this.weeklyKg,
    required this.monthlyKg,
    required this.targetKg,
    required this.entries,
  });

  final double weeklyKg;
  final double monthlyKg;
  final double targetKg;
  final List<CarbonEntry> entries;

  double get reductionProgress =>
      targetKg <= 0 ? 0 : (1 - (monthlyKg / targetKg)).clamp(0, 1).toDouble();

  @override
  List<Object?> get props => [weeklyKg, monthlyKg, targetKg, entries];
}
