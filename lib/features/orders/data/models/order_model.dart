import '../../../../core/networking/api_endpoints.dart';
import '../../../../core/utils/json_values.dart';
import '../../domain/entities/order.dart';
import '../../domain/entities/order_line.dart';
import '../../domain/entities/order_photo.dart';
import '../../domain/entities/order_source.dart';
import '../../domain/entities/order_status.dart';

class OrderModel {
  OrderModel._();

  static Order fromJson(Map<String, dynamic> json) {
    final order = tryFromJson(json);
    if (order == null) {
      throw FormatException('Invalid order payload: $json');
    }
    return order;
  }

  static Order? tryFromJson(dynamic raw) {
    final json = JsonValues.asMap(raw);
    if (json == null) return null;
    final orderId = JsonValues.asIntOrNull(json['order_id'] ?? json['id']);
    if (orderId == null) return null;

    final displayId = JsonValues.asString(json['grub_displayid']);
    final receipt = JsonValues.asString(json['receipt_number']);
    return Order(
      id: '$orderId',
      displayId: displayId.isNotEmpty ? displayId : receipt,
      sourceName: JsonValues.asString(json['grub_source_name']),
      receiptNumber: receipt,
      grubOrderId: JsonValues.asStringOrNull(json['grub_order_id']),
      grubSourceId: JsonValues.asStringOrNull(json['grub_source_id']),
      createdAt: JsonValues.asDateTime(json['date_order']),
      amount: JsonValues.asDouble(json['amount_total'] ?? json['amount']),
      status: OrderStatus.parse(json['status']),
      imageCount: JsonValues.asInt(json['image_count']),
      branch: JsonValues.asStringOrNull(json['branch']),
      sessionId: JsonValues.asIntOrNull(json['session_id']),
      configId: JsonValues.asIntOrNull(json['config_id']),
      posState: JsonValues.asStringOrNull(json['state']),
      sourceImageUrl: resolveMediaUrl(
        _imageUrlNode(
          json['source_image_url'] ??
              json['grub_source_image_url'] ??
              json['aggregator_image_url'] ??
              json['image_url'],
        ),
      ),
      images: _photos(json['images']),
      lines: _lines(json['order_lines'] ?? json['lines']),
    );
  }

  static List<Order> listFromJson(dynamic raw) {
    return JsonValues.asList(raw).map(tryFromJson).whereType<Order>().toList();
  }

  static List<OrderLine> _lines(dynamic raw) {
    return JsonValues.asList(raw)
        .map(_lineFromJson)
        .whereType<OrderLine>()
        .toList();
  }

  static OrderLine? _lineFromJson(dynamic raw) {
    final map = JsonValues.asMap(raw);
    if (map == null) return null;
    final name = JsonValues.asString(
      map['name'] ?? map['product'] ?? map['product_name'],
    );
    if (name.isEmpty) return null;
    return OrderLine(
      name: name,
      quantity: JsonValues.asDouble(map['quantity'] ?? map['qty'], fallback: 1),
      imageUrl: resolveMediaUrl(_imageUrlNode(map['image_url'])),
    );
  }

  static String? _imageUrlNode(dynamic raw) {
    if (raw == null || raw == false) return null;
    final nested = JsonValues.asMap(raw);
    if (nested != null) {
      return JsonValues.asStringOrNull(
        nested['url'] ?? nested['src'] ?? nested['download_url'],
      );
    }
    return JsonValues.asStringOrNull(raw);
  }

  static List<OrderPhoto> _photos(dynamic raw) {
    return JsonValues.asList(raw)
        .map(_photoFromJson)
        .whereType<OrderPhoto>()
        .toList();
  }

  static OrderPhoto? _photoFromJson(dynamic raw) {
    final map = JsonValues.asMap(raw);
    if (map == null) return null;
    final id = JsonValues.asIntOrNull(map['id'] ?? map['image_id']);
    if (id == null) return null;
    return OrderPhoto(
      id: id,
      filename: JsonValues.asString(map['filename'], fallback: '$id.jpg'),
      mimetype: JsonValues.asStringOrNull(map['mimetype']),
      downloadUrl: resolveImageUrl(
        imageId: id,
        downloadUrl: JsonValues.asStringOrNull(map['download_url']),
      ),
    );
  }

  static String resolveImageUrl({required int imageId, String? downloadUrl}) {
    return resolveMediaUrl(downloadUrl) ??
        '${ApiEndpoints.baseUrl}${ApiEndpoints.imageDownload(imageId)}';
  }

  static String? resolveMediaUrl(String? url) {
    final raw = url?.trim() ?? '';
    if (raw.isEmpty) return null;
    if (raw.startsWith('http://') || raw.startsWith('https://')) {
      final uri = Uri.tryParse(raw);
      final host = (uri?.host ?? '').toLowerCase();
      if (host.isNotEmpty &&
          !host.contains('your_odoo') &&
          host != 'example.com') {
        return raw;
      }
      final path = uri?.path ?? '';
      if (path.isEmpty) return null;
      return '${ApiEndpoints.baseUrl}${path.startsWith('/') ? path : '/$path'}';
    }
    if (RegExp(r'^\d+$').hasMatch(raw)) return null;
    if (raw.startsWith('/')) return '${ApiEndpoints.baseUrl}$raw';
    return '${ApiEndpoints.baseUrl}/$raw';
  }

  static List<OrderSource> sourcesFromJson(dynamic raw, List<Order> orders) {
    final parsed = <OrderSource>[];
    for (final item in JsonValues.asList(raw)) {
      final map = JsonValues.asMap(item);
      if (map == null) continue;
      final name = JsonValues.asString(
        map['name'] ?? map['source'] ?? map['grub_source_name'],
      );
      if (name.isEmpty) continue;
      parsed.add(
        OrderSource(
          name: name,
          count: JsonValues.asInt(map['count']),
          imageUrl: resolveMediaUrl(_imageUrlNode(map['image_url'])),
        ),
      );
    }
    if (parsed.isNotEmpty) return parsed;

    final counts = <String, int>{};
    final images = <String, String?>{};
    for (final order in orders) {
      final name = order.sourceName.trim();
      if (name.isEmpty) continue;
      counts[name] = (counts[name] ?? 0) + 1;
      images[name] ??= order.sourceImageUrl;
    }
    final names = counts.keys.toList()
      ..sort((a, b) => (counts[b] ?? 0).compareTo(counts[a] ?? 0));
    return [
      for (final name in names)
        OrderSource(
          name: name,
          count: counts[name]!,
          imageUrl: images[name],
        ),
    ];
  }
}

class SessionOrdersResponse {
  const SessionOrdersResponse({
    required this.code,
    required this.message,
    required this.orders,
    required this.orderCount,
    required this.sources,
  });

  final int code;
  final String message;
  final List<Order> orders;
  final int orderCount;
  final List<OrderSource> sources;

  factory SessionOrdersResponse.fromJson(dynamic raw) {
    final json = JsonValues.unwrapRpc(raw);
    final orders = OrderModel.listFromJson(json['orders']);
    final sources = OrderModel.sourcesFromJson(json['sources'], orders);
    final parsedCount = JsonValues.asIntOrNull(json['order_count']);
    return SessionOrdersResponse(
      code: JsonValues.asInt(json['code']),
      message: JsonValues.asString(json['message']),
      orders: orders,
      orderCount: parsedCount ??
          (sources.isEmpty
              ? orders.length
              : sources.fold<int>(0, (sum, source) => sum + source.count)),
      sources: sources,
    );
  }
}

class OrderDetailResponse {
  const OrderDetailResponse({
    required this.code,
    required this.message,
    required this.order,
  });

  final int code;
  final String message;
  final Order order;

  factory OrderDetailResponse.fromJson(dynamic raw) {
    final json = JsonValues.unwrapRpc(raw);
    final order = OrderModel.tryFromJson(json['order'] ?? json);
    if (order == null) {
      throw const FormatException('Order detail payload was empty.');
    }
    return OrderDetailResponse(
      code: JsonValues.asInt(json['code']),
      message: JsonValues.asString(json['message']),
      order: order,
    );
  }
}
