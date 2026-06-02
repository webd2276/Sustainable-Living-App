import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/app_async_view.dart';
import '../../../shared/widgets/glass_card.dart';
import '../domain/challenge.dart';
import 'challenge_providers.dart';

class ChallengesScreen extends ConsumerWidget {
  const ChallengesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final challenges = ref.watch(challengesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Challenges')),
      body: AppAsyncView(
        value: challenges,
        builder: (context, data) => ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: data.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) =>
              _ChallengeCard(challenge: data[index])
                  .animate()
                  .fadeIn(delay: (70 * index).ms)
                  .slideY(begin: 0.06, end: 0),
        ),
      ),
    );
  }
}

class _ChallengeCard extends ConsumerWidget {
  const _ChallengeCard({required this.challenge});

  final Challenge challenge;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final complete = challenge.progress >= challenge.target;

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: scheme.primaryContainer,
                child: Icon(Icons.emoji_events_outlined, color: scheme.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      challenge.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text('${challenge.cadence.name} - ${challenge.xp} XP'),
                  ],
                ),
              ),
              Chip(label: Text(challenge.badge)),
            ],
          ),
          const SizedBox(height: 12),
          Text(challenge.description),
          const SizedBox(height: 12),
          LinearProgressIndicator(value: challenge.completion),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${challenge.progress}/${challenge.target} actions',
                ),
              ),
              FilledButton.tonalIcon(
                onPressed: complete
                    ? null
                    : () => ref
                          .read(challengeProgressControllerProvider.notifier)
                          .increment(challenge),
                icon: Icon(complete ? Icons.check : Icons.add_task_outlined),
                label: Text(complete ? 'Done' : 'Progress'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
