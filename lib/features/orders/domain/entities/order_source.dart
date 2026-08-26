class OrderSource {
  const OrderSource({required this.name, required this.count, this.imageUrl});

  final String name;
  final int count;
  final String? imageUrl;

  bool get hasImage => imageUrl != null && imageUrl!.isNotEmpty;
}
