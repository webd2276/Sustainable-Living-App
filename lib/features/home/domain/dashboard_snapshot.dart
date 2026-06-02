import 'package:equatable/equatable.dart';

import '../../../shared/models/eco_models.dart';

class DashboardSnapshot extends Equatable {
  const DashboardSnapshot({
    required this.score,
    required this.streakDays,
    required this.metrics,
    required this.tip,
    required this.aiRecommendations,
  });

  final int score;
  final int streakDays;
  final List<SustainabilityMetric> metrics;
  final EcoTip tip;
  final List<String> aiRecommendations;

  @override
  List<Object?> get props => [
    score,
    streakDays,
    metrics,
    tip,
    aiRecommendations,
  ];
}
