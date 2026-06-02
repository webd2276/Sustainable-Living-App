import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../shared/widgets/app_async_view.dart';
import '../../../shared/widgets/glass_card.dart';
import '../domain/eco_product.dart';
import 'eco_product_providers.dart';

class EcoProductsScreen extends ConsumerWidget {
  const EcoProductsScreen({super.key});

  static const categories = [
    'All',
    'Reusable products',
    'Organic food',
    'Sustainable fashion',
    'Eco appliances',
    'Solar products',
    'Zero waste products',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(ecoProductsProvider);
    final selectedCategory = ref.watch(productCategoryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Eco Products')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: TextField(
              onChanged: (value) =>
                  ref.read(productSearchQueryProvider.notifier).set(value),
              decoration: const InputDecoration(
                hintText: 'Search sustainable products',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          SizedBox(
            height: 56,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = categories[index];
                return ChoiceChip(
                  label: Text(category),
                  selected: selectedCategory == category,
                  onSelected: (_) =>
                      ref.read(productCategoryProvider.notifier).set(category),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: DropdownButtonFormField<ProductSortOption>(
              initialValue: ref.watch(productSortProvider),
              decoration: const InputDecoration(
                labelText: 'Sort products',
                prefixIcon: Icon(Icons.sort),
              ),
              items: [
                for (final option in ProductSortOption.values)
                  DropdownMenuItem(value: option, child: Text(option.label)),
              ],
              onChanged: (value) {
                if (value != null) {
                  ref.read(productSortProvider.notifier).set(value);
                }
              },
            ),
          ),
          Expanded(
            child: AppAsyncView(
              value: products,
              builder: (context, data) => ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: data.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) => _ProductCard(data[index]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard(this.product);

  final EcoProduct product;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Row(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.shopping_bag_outlined),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(product.description),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    Chip(label: Text('${product.sustainabilityScore}/100')),
                    Chip(label: Text('\$${product.price.toStringAsFixed(0)}')),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Open product',
            onPressed: () => launchUrl(Uri.parse(product.affiliateUrl)),
            icon: const Icon(Icons.open_in_new),
          ),
        ],
      ),
    );
  }
}
