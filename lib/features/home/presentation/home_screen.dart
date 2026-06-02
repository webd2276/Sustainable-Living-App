import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_async_view.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/section_header.dart';
import 'home_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(dashboardSnapshotProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Today'),
        actions: [
          IconButton(
            tooltip: 'Profile',
            onPressed: () => context.go('/profile'),
            icon: const Icon(Icons.account_circle_outlined),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.go('/settings'),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(dashboardSnapshotProvider),
        child: AppAsyncView(
          value: snapshot,
          builder: (context, data) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: AppTheme.ecoGradient(context),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Sustainability score',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(color: Colors.white),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${data.score}',
                            style: Theme.of(context).textTheme.displayMedium
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                ),
                          ),
                          Text(
                            '${data.streakDays} day eco streak',
                            style: const TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 112,
                      height: 112,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CircularProgressIndicator(
                            value: data.score / 100,
                            strokeWidth: 12,
                            color: Colors.white,
                            backgroundColor: Colors.white30,
                          ),
                          const Center(
                            child: Icon(
                              Icons.eco,
                              color: Colors.white,
                              size: 42,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn().slideY(begin: 0.08, end: 0),
              const SizedBox(height: 20),
              const SectionHeader(title: 'Progress overview'),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth > 720 ? 3 : 1;
                  return GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    itemCount: data.metrics.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      mainAxisExtent: columns == 1 ? 128 : 152,
                    ),
                    itemBuilder: (context, index) {
                      final metric = data.metrics[index];
                      return GlassCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(metric.label, maxLines: 1),
                            const Spacer(),
                            Text(
                              '${metric.value.toStringAsFixed(1)} ${metric.unit}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            Text(
                              '${metric.delta > 0 ? '+' : ''}${metric.delta}% vs last week',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
              const SizedBox(height: 20),
              const SectionHeader(title: 'Weekly analytics'),
              GlassCard(
                child: SizedBox(
                  height: 180,
                  child: BarChart(
                    BarChartData(
                      borderData: FlBorderData(show: false),
                      titlesData: const FlTitlesData(show: false),
                      gridData: const FlGridData(show: false),
                      barGroups: [
                        for (var i = 0; i < 7; i++)
                          BarChartGroupData(
                            x: i,
                            barRods: [
                              BarChartRodData(
                                toY: [22, 18, 26, 15, 12, 17, 10][i].toDouble(),
                                color: Theme.of(context).colorScheme.primary,
                                width: 16,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const SectionHeader(title: 'AI recommendations'),
              for (final recommendation in data.aiRecommendations)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: GlassCard(
                    child: Row(
                      children: [
                        const Icon(Icons.auto_awesome_outlined),
                        const SizedBox(width: 12),
                        Expanded(child: Text(recommendation)),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              GlassCard(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.lightbulb_outline),
                  title: Text(data.tip.title),
                  subtitle: Text(data.tip.body),
                ),
              ),
              const SizedBox(height: 20),
              const SectionHeader(title: 'All modules'),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth > 720 ? 4 : 2;
                  final modules = [
                    _ModuleAction(Icons.co2_outlined, 'Carbon', '/carbon'),
                    _ModuleAction(
                      Icons.shopping_bag_outlined,
                      'Products',
                      '/products',
                    ),
                    _ModuleAction(
                      Icons.emoji_events_outlined,
                      'Challenges',
                      '/challenges',
                    ),
                    _ModuleAction(
                      Icons.verified_outlined,
                      'Labels',
                      '/certifications',
                    ),
                    _ModuleAction(Icons.delete_outline, 'Waste', '/waste'),
                    _ModuleAction(
                      Icons.restaurant_outlined,
                      'Recipes',
                      '/recipes',
                    ),
                    _ModuleAction(Icons.bolt_outlined, 'Energy', '/energy'),
                    _ModuleAction(Icons.map_outlined, 'Travel', '/travel'),
                    _ModuleAction(
                      Icons.forum_outlined,
                      'Community',
                      '/community',
                    ),
                    _ModuleAction(
                      Icons.menu_book_outlined,
                      'Learn',
                      '/education',
                    ),
                    _ModuleAction(
                      Icons.photo_library_outlined,
                      'Gallery',
                      '/gallery',
                    ),
                    _ModuleAction(
                      Icons.contact_support_outlined,
                      'Contact',
                      '/contact',
                    ),
                    _ModuleAction(Icons.info_outline, 'About', '/about'),
                  ];
                  return GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    itemCount: modules.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      mainAxisExtent: 92,
                    ),
                    itemBuilder: (context, index) {
                      final module = modules[index];
                      return GlassCard(
                        onTap: () => context.go(module.path),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(module.icon),
                            const Spacer(),
                            Text(
                              module.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModuleAction {
  const _ModuleAction(this.icon, this.label, this.path);

  final IconData icon;
  final String label;
  final String path;
}
