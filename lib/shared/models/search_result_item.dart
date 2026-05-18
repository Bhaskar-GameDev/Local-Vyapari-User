enum SearchResultType {
  product,
  shop,
  category,
}

class SearchResultItem {
  const SearchResultItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.type,
    this.imageUrl,
    this.price,
    this.offerPrice,
  });

  final String id;
  final String title;
  final String subtitle;
  final SearchResultType type;
  final String? imageUrl;
  final num? price;
  final num? offerPrice;
}

