import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/models/eco_models.dart';
import '../../carbon_tracker/data/carbon_repository_impl.dart';
import '../domain/dashboard_snapshot.dart';

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return DashboardRepository(ref);
});

class DashboardRepository {
  DashboardRepository(this._ref);

  final Ref _ref;

  Future<DashboardSnapshot> snapshot() async {
    final carbon = await _ref.watch(carbonRepositoryProvider).getSummary();
    final carbonScore = (100 - carbon.monthlyKg / 6).clamp(45, 96).round();

    return DashboardSnapshot(
      score: carbonScore,
      streakDays: 12,
      metrics: [
        SustainabilityMetric(
          label: 'Carbon this week',
          value: carbon.weeklyKg,
          unit: 'kg',
          delta: -8.4,
        ),
        const SustainabilityMetric(
          label: 'Waste diverted',
          value: 18,
          unit: 'kg',
          delta: 12.2,
        ),
        const SustainabilityMetric(
          label: 'Energy saved',
          value: 42,
          unit: 'kWh',
          delta: 6.1,
        ),
      ],
      tip: const EcoTip(
        title: 'Batch errands by area',
        body:
            'Combining short trips can cut transport emissions and save time.',
        category: 'transport',
      ),
      aiRecommendations: [
        if (carbon.weeklyKg > 60)
          'Your transport footprint is trending high. Try replacing one car trip with public transit this week.',
        'Swap two mixed meals for plant-forward meals to reduce meal emissions without a strict diet shift.',
        'Schedule laundry on cold water and air dry heavier items to reduce energy demand.',
      ],
    );
  }
}
