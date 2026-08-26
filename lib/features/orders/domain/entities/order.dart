import '../../../../core/constants/app_constants.dart';
import 'order_line.dart';
import 'order_photo.dart';
import 'order_status.dart';

class Order {
  const Order({
    required this.id,
    required this.displayId,
    required this.sourceName,
    required this.receiptNumber,
    required this.createdAt,
    required this.amount,
    required this.status,
    required this.imageCount,
    this.grubOrderId,
    this.grubSourceId,
    this.branch,
    this.sessionId,
    this.configId,
    this.posState,
    this.sourceImageUrl,
    this.images = const [],
    this.lines = const [],
  });

  final String id;
  final String displayId;
  final String sourceName;
  final String receiptNumber;
  final String? grubOrderId;
  final String? grubSourceId;
  final DateTime createdAt;
  final double amount;
  final OrderStatus status;
  final int imageCount;
  final String? branch;
  final int? sessionId;
  final int? configId;
  final String? posState;
  final String? sourceImageUrl;
  final List<OrderPhoto> images;
  final List<OrderLine> lines;

  String get title => displayId.isNotEmpty ? displayId : receiptNumber;

  String get subtitle {
    final parts = <String>[
      if (sourceName.isNotEmpty) sourceName,
      if (receiptNumber.isNotEmpty && receiptNumber != title) receiptNumber,
    ];
    return parts.join('  ·  ');
  }

  String get itemsLabel {
    if (lines.isEmpty) return '';
    final first = lines.first.name;
    if (lines.length == 1) return first;
    return '$first  +${lines.length - 1}';
  }

  bool get imagesSubmitted =>
      status == OrderStatus.submitted || imageCount > 0 || images.isNotEmpty;

  bool get canSubmitImages => !imagesSubmitted;

  int get requiredImageCount => AppConstants.minImageCount;

  Order mergedWith(Order detail) {
    return copyWith(
      status: detail.status,
      imageCount: detail.imageCount,
      images: detail.images,
      displayId: detail.displayId.isNotEmpty ? detail.displayId : displayId,
      sourceName: detail.sourceName.isNotEmpty ? detail.sourceName : sourceName,
      receiptNumber: detail.receiptNumber.isNotEmpty
          ? detail.receiptNumber
          : receiptNumber,
      amount: detail.amount > 0 ? detail.amount : amount,
      branch: detail.branch ?? branch,
      sourceImageUrl: detail.sourceImageUrl ?? sourceImageUrl,
      lines: detail.lines.isNotEmpty ? detail.lines : lines,
    );
  }

  Order copyWith({
    OrderStatus? status,
    int? imageCount,
    List<OrderPhoto>? images,
    List<OrderLine>? lines,
    String? displayId,
    String? sourceName,
    String? receiptNumber,
    double? amount,
    String? branch,
    String? sourceImageUrl,
  }) {
    return Order(
      id: id,
      displayId: displayId ?? this.displayId,
      sourceName: sourceName ?? this.sourceName,
      receiptNumber: receiptNumber ?? this.receiptNumber,
      createdAt: createdAt,
      amount: amount ?? this.amount,
      status: status ?? this.status,
      imageCount: imageCount ?? this.imageCount,
      grubOrderId: grubOrderId,
      grubSourceId: grubSourceId,
      branch: branch ?? this.branch,
      sessionId: sessionId,
      configId: configId,
      posState: posState,
      sourceImageUrl: sourceImageUrl ?? this.sourceImageUrl,
      images: images ?? this.images,
      lines: lines ?? this.lines,
    );
  }
}
