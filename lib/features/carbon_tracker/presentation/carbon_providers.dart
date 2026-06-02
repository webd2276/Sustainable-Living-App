import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/carbon_repository_impl.dart';
import '../domain/carbon_entry.dart';

final carbonSummaryProvider = FutureProvider<CarbonSummary>((ref) {
  return ref.watch(carbonRepositoryProvider).getSummary();
});

final carbonEntriesProvider = FutureProvider<List<CarbonEntry>>((ref) {
  return ref.watch(carbonRepositoryProvider).listEntries();
});

final carbonEntryControllerProvider =
    AsyncNotifierProvider<CarbonEntryController, void>(
      CarbonEntryController.new,
    );

class CarbonEntryController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<void> addEntry({
    required CarbonCategory category,
    required double amount,
    String? subtype,
    String? note,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref
          .read(carbonRepositoryProvider)
          .addEntry(
            category: category,
            amount: amount,
            subtype: subtype,
            note: note,
          );
      ref.invalidate(carbonSummaryProvider);
      ref.invalidate(carbonEntriesProvider);
    });
  }
}
