class OrderPhoto {
  const OrderPhoto({
    required this.id,
    required this.filename,
    required this.downloadUrl,
    this.mimetype,
  });

  final int id;
  final String filename;
  final String downloadUrl;
  final String? mimetype;

  String get heroTag => 'order-photo-$id';
}
