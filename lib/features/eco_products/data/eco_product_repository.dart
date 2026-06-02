import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/eco_product.dart';

final ecoProductRepositoryProvider = Provider<EcoProductRepository>(
  (ref) => const EcoProductRepository(),
);

class EcoProductRepository {
  const EcoProductRepository();

  Future<List<EcoProduct>> search({
    String query = '',
    String category = 'All',
    ProductSortOption sort = ProductSortOption.recommended,
  }) async {
    final normalized = query.trim().toLowerCase();
    final results = _catalog.where((product) {
      final matchesCategory = category == 'All' || product.category == category;
      final matchesQuery =
          normalized.isEmpty ||
          product.name.toLowerCase().contains(normalized) ||
          product.description.toLowerCase().contains(normalized) ||
          product.tags.any((tag) => tag.toLowerCase().contains(normalized));
      return matchesCategory && matchesQuery;
    }).toList();

    return switch (sort) {
      ProductSortOption.recommended => results,
      ProductSortOption.scoreHigh =>
        results..sort(
          (a, b) => b.sustainabilityScore.compareTo(a.sustainabilityScore),
        ),
      ProductSortOption.priceLow =>
        results..sort((a, b) => a.price.compareTo(b.price)),
      ProductSortOption.priceHigh =>
        results..sort((a, b) => b.price.compareTo(a.price)),
    };
  }
}

const _catalog = [
  EcoProduct(
    id: 'steel-bottle',
    name: 'Insulated steel bottle',
    category: 'Reusable products',
    description: 'Durable bottle that replaces disposable plastic bottles.',
    price: 28,
    sustainabilityScore: 94,
    affiliateUrl: 'https://example.com/products/steel-bottle',
    imageUrl: '',
    tags: ['zero waste', 'travel', 'hydration'],
  ),
  EcoProduct(
    id: 'solar-bank',
    name: 'Solar power bank',
    category: 'Solar products',
    description: 'Portable charging for low-grid and travel use.',
    price: 46,
    sustainabilityScore: 87,
    affiliateUrl: 'https://example.com/products/solar-bank',
    imageUrl: '',
    tags: ['solar', 'energy', 'travel'],
  ),
  EcoProduct(
    id: 'organic-pantry',
    name: 'Organic pantry starter',
    category: 'Organic food',
    description: 'Staples selected for lower pesticide and packaging impact.',
    price: 34,
    sustainabilityScore: 82,
    affiliateUrl: 'https://example.com/products/organic-pantry',
    imageUrl: '',
    tags: ['food', 'organic', 'low waste'],
  ),
  EcoProduct(
    id: 'led-starter',
    name: 'LED home starter kit',
    category: 'Eco appliances',
    description: 'Efficient bulbs that lower household electricity use.',
    price: 22,
    sustainabilityScore: 90,
    affiliateUrl: 'https://example.com/products/led-starter',
    imageUrl: '',
    tags: ['energy star', 'appliance', 'electricity'],
  ),
  EcoProduct(
    id: 'linen-shirt',
    name: 'Certified linen shirt',
    category: 'Sustainable fashion',
    description: 'Natural fiber garment from audited supply chains.',
    price: 72,
    sustainabilityScore: 79,
    affiliateUrl: 'https://example.com/products/linen-shirt',
    imageUrl: '',
    tags: ['fashion', 'natural fiber', 'capsule wardrobe'],
  ),
  EcoProduct(
    id: 'compost-bin',
    name: 'Countertop compost bin',
    category: 'Zero waste products',
    description: 'Odor-filtered food scrap storage for compost routines.',
    price: 31,
    sustainabilityScore: 89,
    affiliateUrl: 'https://example.com/products/compost-bin',
    imageUrl: '',
    tags: ['compost', 'kitchen', 'waste reduction'],
  ),
];
