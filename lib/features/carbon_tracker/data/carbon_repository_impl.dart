import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/cache/cache_service.dart';
import '../domain/carbon_calculator.dart';
import '../domain/carbon_entry.dart';
import '../domain/carbon_repository.dart';

final carbonCalculatorProvider = Provider<CarbonCalculator>(
  (ref) => const CarbonCalculator(),
);

final carbonRepositoryProvider = Provider<CarbonRepository>((ref) {
  return LocalCarbonRepository(
    cache: ref.watch(cacheServiceProvider),
    calculator: ref.watch(carbonCalculatorProvider),
  );
});

class LocalCarbonRepository implements CarbonRepository {
  LocalCarbonRepository({
    required CacheService cache,
    required CarbonCalculator calculator,
  }) : _cache = cache,
       _calculator = calculator;

  static const _entriesKey = 'carbon_entries';
  static const _targetKg = 450.0;

  final CacheService _cache;
  final CarbonCalculator _calculator;

  @override
  Future<List<CarbonEntry>> listEntries() async {
    final rawEntries = _cache.read<List<dynamic>>(_entriesKey) ?? [];
    final entries =
        rawEntries
            .whereType<Map<dynamic, dynamic>>()
            .map(CarbonEntry.fromJson)
            .toList()
          ..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
    return entries;
  }

  @override
  Future<CarbonEntry> addEntry({
    required CarbonCategory category,
    required double amount,
    String? subtype,
    String? note,
  }) async {
    final entry = CarbonEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      category: category,
      amount: amount,
      unit: _calculator.unitFor(category),
      kgCo2e: _calculator.calculateKgCo2e(
        category: category,
        amount: amount,
        subtype: subtype,
      ),
      recordedAt: DateTime.now(),
      note: note,
    );

    final entries = [entry, ...await listEntries()];
    await _cache.write(
      _entriesKey,
      entries.map((entry) => entry.toJson()).toList(),
    );
    return entry;
  }

  @override
  Future<CarbonSummary> getSummary() async {
    final entries = await listEntries();
    final now = DateTime.now();
    final weekStart = now.subtract(const Duration(days: 7));
    final monthStart = DateTime(now.year, now.month);

    double sumSince(DateTime date) {
      return entries
          .where((entry) => entry.recordedAt.isAfter(date))
          .fold<double>(0, (total, entry) => total + entry.kgCo2e);
    }

    return CarbonSummary(
      weeklyKg: double.parse(sumSince(weekStart).toStringAsFixed(2)),
      monthlyKg: double.parse(sumSince(monthStart).toStringAsFixed(2)),
      targetKg: _targetKg,
      entries: entries,
    );
  }
}
