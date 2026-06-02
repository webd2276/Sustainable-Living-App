import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/challenge_repository.dart';
import '../domain/challenge.dart';

final challengesProvider = FutureProvider<List<Challenge>>((ref) {
  return ref.watch(challengeRepositoryProvider).listChallenges();
});

final challengeProgressControllerProvider =
    AsyncNotifierProvider<ChallengeProgressController, void>(
      ChallengeProgressController.new,
    );

class ChallengeProgressController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<void> increment(Challenge challenge) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final next = (challenge.progress + 1).clamp(0, challenge.target);
      await ref
          .read(challengeRepositoryProvider)
          .updateProgress(challenge.id, next);
      ref.invalidate(challengesProvider);
    });
  }
}
