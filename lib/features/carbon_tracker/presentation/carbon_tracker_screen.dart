import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../shared/widgets/app_async_view.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/section_header.dart';
import '../domain/carbon_entry.dart';
import 'carbon_providers.dart';

class CarbonTrackerScreen extends ConsumerWidget {
  const CarbonTrackerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(carbonSummaryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Carbon Tracker')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddEntry(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Log'),
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(carbonSummaryProvider),
        child: AppAsyncView(
          value: summary,
          builder: (context, data) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${data.monthlyKg.toStringAsFixed(1)} kg CO2e',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 8),
                    Text('Monthly footprint target: ${data.targetKg} kg'),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(value: data.reductionProgress),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const SectionHeader(title: 'Category mix'),
              SizedBox(height: 220, child: _CarbonPie(entries: data.entries)),
              const SizedBox(height: 20),
              const SectionHeader(title: 'Recent activity'),
              const SizedBox(height: 8),
              for (final entry in data.entries.take(10))
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _EntryTile(entry: entry),
                ),
              if (data.entries.isEmpty)
                const GlassCard(
                  child: Text('Log your first activity to build a baseline.'),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddEntry(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => const _AddCarbonEntrySheet(),
    );
  }
}

class _CarbonPie extends StatelessWidget {
  const _CarbonPie({required this.entries});

  final List<CarbonEntry> entries;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final totals = <CarbonCategory, double>{
      for (final category in CarbonCategory.values) category: 0,
    };
    for (final entry in entries) {
      totals[entry.category] = (totals[entry.category] ?? 0) + entry.kgCo2e;
    }

    final sections = totals.entries
        .where((entry) => entry.value > 0)
        .map(
          (entry) => PieChartSectionData(
            value: entry.value,
            title: entry.key.name,
            color: switch (entry.key) {
              CarbonCategory.transport => scheme.primary,
              CarbonCategory.electricity => scheme.tertiary,
              CarbonCategory.water => Colors.blue,
              CarbonCategory.flights => Colors.indigo,
              CarbonCategory.fuel => scheme.error,
              CarbonCategory.food => scheme.secondary,
              CarbonCategory.shopping => Colors.purple,
            },
            radius: 72,
            titleStyle: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(color: Colors.white),
          ),
        )
        .toList();

    if (sections.isEmpty) {
      return const Center(child: Text('No chart data yet'));
    }

    return PieChart(
      PieChartData(centerSpaceRadius: 42, sectionsSpace: 2, sections: sections),
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({required this.entry});

  final CarbonEntry entry;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Row(
        children: [
          CircleAvatar(child: Icon(_iconFor(entry.category))),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.category.name,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  '${entry.amount} ${entry.unit} - ${DateFormat.yMMMd().format(entry.recordedAt)}',
                ),
              ],
            ),
          ),
          Text('${entry.kgCo2e.toStringAsFixed(1)} kg'),
        ],
      ),
    );
  }

  IconData _iconFor(CarbonCategory category) {
    return switch (category) {
      CarbonCategory.transport => Icons.directions_car_outlined,
      CarbonCategory.electricity => Icons.bolt_outlined,
      CarbonCategory.water => Icons.water_drop_outlined,
      CarbonCategory.flights => Icons.flight_takeoff_outlined,
      CarbonCategory.fuel => Icons.local_gas_station_outlined,
      CarbonCategory.food => Icons.restaurant_outlined,
      CarbonCategory.shopping => Icons.shopping_bag_outlined,
    };
  }
}

class _AddCarbonEntrySheet extends ConsumerStatefulWidget {
  const _AddCarbonEntrySheet();

  @override
  ConsumerState<_AddCarbonEntrySheet> createState() =>
      _AddCarbonEntrySheetState();
}

class _AddCarbonEntrySheetState extends ConsumerState<_AddCarbonEntrySheet> {
  final _amount = TextEditingController();
  CarbonCategory _category = CarbonCategory.transport;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loading = ref.watch(carbonEntryControllerProvider).isLoading;
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<CarbonCategory>(
            initialValue: _category,
            decoration: const InputDecoration(labelText: 'Category'),
            items: [
              for (final category in CarbonCategory.values)
                DropdownMenuItem(value: category, child: Text(category.name)),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() => _category = value);
              }
            },
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Amount'),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: loading ? null : _save,
            icon: const Icon(Icons.save_outlined),
            label: const Text('Save entry'),
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    final amount = double.tryParse(_amount.text.trim());
    if (amount == null || amount <= 0) {
      return;
    }
    await ref
        .read(carbonEntryControllerProvider.notifier)
        .addEntry(category: _category, amount: amount);
    if (mounted) {
      Navigator.of(context).pop();
    }
  }
}
