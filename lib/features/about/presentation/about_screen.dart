import 'package:flutter/material.dart';

import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/section_header.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final services = [
      (
        Icons.co2_outlined,
        'Carbon footprint tracking',
        'Log transport, energy, food, shopping, and fuel activity to understand your impact.',
      ),
      (
        Icons.shopping_bag_outlined,
        'Eco product guidance',
        'Search, filter, and sort sustainable alternatives for daily purchases.',
      ),
      (
        Icons.menu_book_outlined,
        'Education and labels',
        'Learn practical habits plus common certifications such as Fair Trade, Organic, and Energy Star.',
      ),
      (
        Icons.groups_outlined,
        'Community support',
        'Share challenges, progress, and success stories with other users.',
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('About Us')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GlassCard(
            child: Text(
              'Sustainable Living Guide helps people adopt greener routines through tracking, education, product suggestions, and simple daily actions.',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          const SizedBox(height: 20),
          const SectionHeader(title: 'Services'),
          for (final service in services)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GlassCard(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(service.$1),
                  title: Text(service.$2),
                  subtitle: Text(service.$3),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
