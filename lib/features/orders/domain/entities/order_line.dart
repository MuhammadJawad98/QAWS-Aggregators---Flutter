class OrderLine {
  const OrderLine({required this.name, required this.quantity, this.imageUrl});

  final String name;
  final double quantity;
  final String? imageUrl;

  bool get hasImage => imageUrl != null && imageUrl!.isNotEmpty;

  String get quantityLabel {
    if (quantity == quantity.roundToDouble()) {
      return '${quantity.toInt()}';
    }
    return quantity.toString();
  }
}
