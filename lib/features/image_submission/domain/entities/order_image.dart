enum ImageSlotStatus { empty, capturing, uploaded, failed }

class OrderImage {
  const OrderImage({
    required this.slotIndex,
    required this.status,
    this.path,
    this.errorMessage,
  });

  final int slotIndex;
  final ImageSlotStatus status;
  final String? path;
  final String? errorMessage;

  bool get isReady => status == ImageSlotStatus.uploaded && path != null;

  OrderImage copyWith({
    ImageSlotStatus? status,
    String? path,
    String? errorMessage,
    bool clearPath = false,
  }) {
    return OrderImage(
      slotIndex: slotIndex,
      status: status ?? this.status,
      path: clearPath ? null : (path ?? this.path),
      errorMessage: errorMessage,
    );
  }
}
