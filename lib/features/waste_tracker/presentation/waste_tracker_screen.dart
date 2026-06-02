import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/section_header.dart';

class WasteTrackerScreen extends StatelessWidget {
  const WasteTrackerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Waste Reduction')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SectionHeader(title: 'This week'),
          GlassCard(
            child: Row(
              children: [
                Expanded(
                  child: _ImpactStat(
                    label: 'Recycled',
                    value: '8.5 kg',
                    icon: Icons.recycling,
                  ),
                ),
                Expanded(
                  child: _ImpactStat(
                    label: 'Composted',
                    value: '5.2 kg',
                    icon: Icons.compost_outlined,
                  ),
                ),
                Expanded(
                  child: _ImpactStat(
                    label: 'Plastic avoided',
                    value: '36 pcs',
                    icon: Icons.no_drinks_outlined,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const SectionHeader(title: 'Waste analytics'),
          GlassCard(
            child: SizedBox(
              height: 220,
              child: LineChart(
                LineChartData(
                  borderData: FlBorderData(show: false),
                  gridData: FlGridData(
                    getDrawingHorizontalLine: (_) =>
                        FlLine(color: scheme.outlineVariant, strokeWidth: 1),
                  ),
                  titlesData: const FlTitlesData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: const [
                        FlSpot(0, 12),
                        FlSpot(1, 10),
                        FlSpot(2, 9),
                        FlSpot(3, 7),
                        FlSpot(4, 7),
                        FlSpot(5, 5),
                      ],
                      color: scheme.primary,
                      barWidth: 4,
                      isCurved: true,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.add),
            label: const Text('Log waste action'),
          ),
        ],
      ),
    );
  }
}

class _ImpactStat extends StatelessWidget {
  const _ImpactStat({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon),
        const SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        Text(label, textAlign: TextAlign.center),
      ],
    );
  }
}
