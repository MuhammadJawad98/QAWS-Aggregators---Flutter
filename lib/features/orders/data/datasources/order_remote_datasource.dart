import 'dart:typed_data';

import '../../../../core/networking/api_client.dart';
import '../../../../core/networking/api_endpoints.dart';
import '../../../../core/utils/json_values.dart';
import '../../domain/entities/order.dart';
import '../../domain/entities/order_photo.dart';
import '../../domain/entities/session_orders.dart';
import '../models/order_model.dart';

class OrderRemoteDataSource {
  OrderRemoteDataSource(this._client);

  final ApiClient _client;

  Future<SessionOrders> getOrders(int sessionId) async {
    final payload = await _client.postJson(
      ApiEndpoints.sessionOrders,
      data: {'session_id': sessionId},
    );
    final response = SessionOrdersResponse.fromJson(payload);
    ReconResult({'code': response.code, 'message': response.message})
        .ensureOk(allow: {204});
    return SessionOrders(
      orders: response.orders,
      orderCount: response.orderCount,
      sources: response.sources,
    );
  }

  Future<Order> getOrder(String id) async {
    final payload = await _client.postJson(
      ApiEndpoints.orderDetail,
      data: {'order_id': JsonValues.asInt(id)},
    );
    final response = OrderDetailResponse.fromJson(payload);
    ReconResult({'code': response.code, 'message': response.message})
        .ensureOk();
    return response.order;
  }

  Future<Uint8List> downloadImage(OrderPhoto photo) {
    final target = photo.downloadUrl.isNotEmpty
        ? photo.downloadUrl
        : ApiEndpoints.imageDownload(photo.id);
    return _client.getBytes(target);
  }
}
