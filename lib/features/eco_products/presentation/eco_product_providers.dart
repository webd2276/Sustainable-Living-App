import 'package:flutter_riverpod/flutter_riverpod.dart'
    show FutureProvider, Notifier, NotifierProvider;

import '../data/eco_product_repository.dart';
import '../domain/eco_product.dart';

final productSearchQueryProvider = NotifierProvider<ProductSearchQuery, String>(
  ProductSearchQuery.new,
);
final productCategoryProvider = NotifierProvider<ProductCategory, String>(
  ProductCategory.new,
);
final productSortProvider = NotifierProvider<ProductSort, ProductSortOption>(
  ProductSort.new,
);

final ecoProductsProvider = FutureProvider<List<EcoProduct>>((ref) {
  return ref
      .watch(ecoProductRepositoryProvider)
      .search(
        query: ref.watch(productSearchQueryProvider),
        category: ref.watch(productCategoryProvider),
        sort: ref.watch(productSortProvider),
      );
});

class ProductSearchQuery extends Notifier<String> {
  @override
  String build() => '';

  void set(String value) => state = value;
}

class ProductCategory extends Notifier<String> {
  @override
  String build() => 'All';

  void set(String value) => state = value;
}

class ProductSort extends Notifier<ProductSortOption> {
  @override
  ProductSortOption build() => ProductSortOption.recommended;

  void set(ProductSortOption value) => state = value;
}
