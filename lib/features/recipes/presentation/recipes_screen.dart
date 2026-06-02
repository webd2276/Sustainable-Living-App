import 'package:flutter/material.dart';

import '../../../shared/widgets/glass_card.dart';

class RecipesScreen extends StatelessWidget {
  const RecipesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final recipes = [
      ('Lentil power bowl', 'Plant-based', '34 min', 91),
      ('Seasonal vegetable curry', 'Budget-aware', '28 min', 88),
      ('Chickpea salad wraps', 'Low waste', '18 min', 84),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Recipes & Planner')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: recipes.length + 1,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          if (index == 0) {
            return GlassCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.auto_awesome_outlined),
                title: const Text('AI meal plan'),
                subtitle: const Text(
                  'Balanced around seasonal ingredients, budget, and lower carbon meals.',
                ),
                trailing: FilledButton(
                  onPressed: () {},
                  child: const Text('Generate'),
                ),
              ),
            );
          }
          final recipe = recipes[index - 1];
          return GlassCard(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const CircleAvatar(
                child: Icon(Icons.restaurant_outlined),
              ),
              title: Text(recipe.$1),
              subtitle: Text('${recipe.$2} - ${recipe.$3}'),
              trailing: Chip(label: Text('${recipe.$4}/100')),
            ),
          );
        },
      ),
    );
  }
}
