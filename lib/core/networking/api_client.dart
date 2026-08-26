import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kDebugMode;

import '../errors/app_exception.dart';
import '../utils/json_values.dart';
import 'api_debug_logger.dart';
import 'api_endpoints.dart';

class ApiClient {
  ApiClient({Dio? dio, ApiDebugLogger? logger})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: ApiEndpoints.baseUrl,
              connectTimeout: const Duration(seconds: 20),
              receiveTimeout: const Duration(seconds: 60),
              sendTimeout: const Duration(seconds: 90),
              headers: const {
                'Accept': 'application/json',
                'Content-Type': 'application/json',
              },
            ),
          ) {
    final debugLogger = logger ?? ApiDebugLogger();
    if (kDebugMode &&
        !_dio.interceptors.any((item) => item is ApiDebugLogger)) {
      _dio.interceptors.add(debugLogger);
    }
  }

  final Dio _dio;

  Dio get raw => _dio;

  Future<Map<String, dynamic>> postJson(
    String path, {
    required Map<String, dynamic> data,
  }) async {
    final response = await _guard(() => _dio.post<dynamic>(path, data: data));
    return _unwrap(response.data);
  }

  Future<Uint8List> getBytes(String pathOrUrl) async {
    final response = await _guard(
      () => _dio.get<List<int>>(
        pathOrUrl,
        options: Options(
          responseType: ResponseType.bytes,
          followRedirects: true,
          headers: const {
            'Accept': 'image/jpeg,image/png,image/webp,image/*,*/*',
          },
        ),
      ),
    );
    final data = response.data;
    if (data == null || data.isEmpty) {
      throw const EmptyResponseException(
        message: 'This photo could not be downloaded.',
      );
    }
    return _asImageBytes(data);
  }

  Future<T> _guard<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (error) {
      throw _mapDio(error);
    }
  }

  Map<String, dynamic> _unwrap(dynamic decoded) {
    return JsonValues.unwrapRpc(decoded);
  }

  Uint8List _asImageBytes(List<int> data) {
    final bytes = data is Uint8List ? data : Uint8List.fromList(data);
    if (!_looksLikeJson(bytes)) return bytes;

    try {
      final map = JsonValues.unwrapRpc(jsonDecode(utf8.decode(bytes)));
      final message = JsonValues.asString(
        map['message'],
        fallback: 'This photo could not be downloaded.',
      );
      throw ServerException(message: message);
    } on AppException {
      rethrow;
    } catch (error) {
      throw ImageException(
        message: 'This photo could not be downloaded.',
        cause: error,
      );
    }
  }

  static bool _looksLikeJson(List<int> data) {
    for (final byte in data) {
      if (byte == 0x20 || byte == 0x09 || byte == 0x0A || byte == 0x0D) {
        continue;
      }
      return byte == 0x7B || byte == 0x5B;
    }
    return false;
  }

  AppException _mapDio(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return TimeoutException(cause: error);
      case DioExceptionType.connectionError:
        return NetworkException(cause: error);
      case DioExceptionType.badResponse:
        final status = error.response?.statusCode ?? 0;
        if (status == 401 || status == 403) {
          return AuthException(cause: error);
        }
        if (status >= 500) {
          return ServerException(cause: error);
        }
        return ServerException(cause: error);
      case DioExceptionType.cancel:
        return const UnknownException(message: 'The request was cancelled.');
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return UnknownException(cause: error);
    }
  }
}

class ReconResult {
  const ReconResult(this.data);

  final Map<String, dynamic> data;

  int get code => JsonValues.asInt(data['code']);
  String get message => JsonValues.asString(
    data['message'],
    fallback: 'Something went wrong. Please try again.',
  );

  bool get isOk => code == 200;
  bool get isEmpty => code == 204;

  void ensureOk({Set<int> allow = const {}}) {
    if (isOk || allow.contains(code)) return;
    switch (code) {
      case 201:
        throw AuthException(message: message);
      case 204:
        throw AuthException(message: message);
      case 401:
        throw AuthException(message: message);
      default:
        throw ServerException(message: message);
    }
  }
}
