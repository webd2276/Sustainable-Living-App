import 'package:equatable/equatable.dart';

enum ProductSortOption {
  recommended('Recommended'),
  scoreHigh('Highest score'),
  priceLow('Lowest price'),
  priceHigh('Highest price');

  const ProductSortOption(this.label);

  final String label;
}

class EcoProduct extends Equatable {
  const EcoProduct({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.price,
    required this.sustainabilityScore,
    required this.affiliateUrl,
    required this.imageUrl,
    required this.tags,
  });

  final String id;
  final String name;
  final String category;
  final String description;
  final double price;
  final int sustainabilityScore;
  final String affiliateUrl;
  final String imageUrl;
  final List<String> tags;

  @override
  List<Object?> get props => [
    id,
    name,
    category,
    description,
    price,
    sustainabilityScore,
    affiliateUrl,
    imageUrl,
    tags,
  ];
}
