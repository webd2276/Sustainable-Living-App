import 'package:flutter/material.dart';

import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/section_header.dart';

class TravelScreen extends StatelessWidget {
  const TravelScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Eco Travel')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          SectionHeader(title: 'Route ideas'),
          GlassCard(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.directions_transit_outlined),
              title: Text('Public transport first'),
              subtitle: Text(
                'Google Maps and Places integration hooks are ready for route optimization and nearby eco suggestions.',
              ),
            ),
          ),
          SizedBox(height: 12),
          GlassCard(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.hotel_outlined),
              title: Text('Eco hotel suggestions'),
              subtitle: Text(
                'Prioritize certified accommodations and walkable areas.',
              ),
            ),
          ),
          SizedBox(height: 12),
          GlassCard(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.groups_outlined),
              title: Text('Carpool opportunities'),
              subtitle: Text(
                'Community rides can reduce per-person trip emissions.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
