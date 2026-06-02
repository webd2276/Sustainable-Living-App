import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/cache/cache_service.dart';
import '../domain/challenge.dart';

final challengeRepositoryProvider = Provider<ChallengeRepository>((ref) {
  return ChallengeRepository(ref.watch(cacheServiceProvider));
});

class ChallengeRepository {
  ChallengeRepository(this._cache);

  static const _cacheKey = 'challenge_progress';

  final CacheService _cache;

  Future<List<Challenge>> listChallenges() async {
    final saved = _cache.read<List<dynamic>>(_cacheKey);
    if (saved != null && saved.isNotEmpty) {
      return saved
          .whereType<Map<dynamic, dynamic>>()
          .map(Challenge.fromJson)
          .toList();
    }
    return _seedChallenges;
  }

  Future<void> updateProgress(String id, int progress) async {
    final challenges = await listChallenges();
    final updated = [
      for (final challenge in challenges)
        challenge.id == id ? challenge.copyWith(progress: progress) : challenge,
    ];
    await _cache.write(
      _cacheKey,
      updated.map((challenge) => challenge.toJson()).toList(),
    );
  }
}

const _seedChallenges = [
  Challenge(
    id: 'plastic-free-week',
    title: 'Plastic-free week',
    description: 'Avoid single-use plastic for seven days.',
    cadence: ChallengeCadence.weekly,
    xp: 600,
    progress: 3,
    target: 7,
    badge: 'Zero Waste',
  ),
  Challenge(
    id: 'no-car-day',
    title: 'No-car challenge',
    description: 'Use walking, biking, or public transit today.',
    cadence: ChallengeCadence.daily,
    xp: 120,
    progress: 0,
    target: 1,
    badge: 'Clean Commute',
  ),
  Challenge(
    id: 'save-electricity',
    title: 'Save electricity',
    description: 'Cut household electricity use across the month.',
    cadence: ChallengeCadence.monthly,
    xp: 900,
    progress: 11,
    target: 30,
    badge: 'Energy Saver',
  ),
];
