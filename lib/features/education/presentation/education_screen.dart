import 'package:flutter/material.dart';

import '../../../shared/widgets/glass_card.dart';

class EducationScreen extends StatelessWidget {
  const EducationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final content = [
      ('Guide', 'Carbon labels: how to read product impact'),
      ('Video', 'Composting basics for small apartments'),
      ('Article', 'Choosing renewable energy plans'),
      ('Infographic', 'Food waste prevention by storage method'),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Learn')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: content.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final item = content[index];
          return GlassCard(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.menu_book_outlined),
              title: Text(item.$2),
              subtitle: Text(item.$1),
              trailing: IconButton(
                tooltip: 'Bookmark',
                onPressed: () {},
                icon: const Icon(Icons.bookmark_border),
              ),
            ),
          );
        },
      ),
    );
  }
}
