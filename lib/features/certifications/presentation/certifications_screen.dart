import 'package:flutter/material.dart';

import '../../../shared/widgets/glass_card.dart';

class CertificationsScreen extends StatelessWidget {
  const CertificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final labels = [
      (
        Icons.verified_outlined,
        'Fair Trade',
        'Looks at fair wages, safer working conditions, and community investment.',
      ),
      (
        Icons.energy_savings_leaf_outlined,
        'Energy Star',
        'Marks energy-efficient appliances and electronics.',
      ),
      (
        Icons.spa_outlined,
        'Organic',
        'Identifies products grown or processed under organic standards.',
      ),
      (
        Icons.forest_outlined,
        'FSC',
        'Indicates paper or wood sourced from responsibly managed forests.',
      ),
      (
        Icons.recycling,
        'Recycled Content',
        'Shows packaging or products made with post-consumer materials.',
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Labels Guide')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: labels.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final label = labels[index];
          return GlassCard(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(label.$1),
              title: Text(label.$2),
              subtitle: Text(label.$3),
            ),
          );
        },
      ),
    );
  }
}
