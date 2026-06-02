import 'carbon_entry.dart';

abstract interface class CarbonRepository {
  Future<List<CarbonEntry>> listEntries();

  Future<CarbonEntry> addEntry({
    required CarbonCategory category,
    required double amount,
    String? subtype,
    String? note,
  });

  Future<CarbonSummary> getSummary();
}
