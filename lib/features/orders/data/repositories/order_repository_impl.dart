import 'dart:typed_data';

import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/order.dart';
import '../../domain/entities/order_photo.dart';
import '../../domain/entities/session_orders.dart';
import '../../domain/repositories/order_repository.dart';
import '../datasources/order_remote_datasource.dart';

class OrderRepositoryImpl implements OrderRepository {
  OrderRepositoryImpl(this._remote);

  final OrderRemoteDataSource _remote;

  @override
  Future<SessionOrders> getOrders(int sessionId) async {
    try {
      return await _remote.getOrders(sessionId);
    } on AppException {
      rethrow;
    } catch (error) {
      throw UnknownException(cause: error);
    }
  }

  @override
  Future<Order> getOrder(String id) async {
    try {
      return await _remote.getOrder(id);
    } on AppException {
      rethrow;
    } on FormatException {
      throw const EmptyResponseException(
        message: 'No order was found for that ID.',
      );
    } catch (error) {
      throw UnknownException(cause: error);
    }
  }

  @override
  Future<Uint8List> downloadImage(OrderPhoto photo) async {
    try {
      return await _remote.downloadImage(photo);
    } on AppException {
      rethrow;
    } catch (error) {
      throw UnknownException(cause: error);
    }
  }
}
