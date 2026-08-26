import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Prints request curls and responses to the terminal in debug builds only.
class ApiDebugLogger extends Interceptor {
  ApiDebugLogger({this.maxValueChars = 160});

  final int maxValueChars;

  static bool get enabled => kDebugMode;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra['_debugStartedAt'] = DateTime.now();
    request(
      method: options.method,
      uri: options.uri,
      headers: options.headers,
      body: options.data,
    );
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    responseLog(
      statusCode: response.statusCode,
      uri: response.requestOptions.uri,
      body: response.data,
      elapsed: _elapsed(response.requestOptions),
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    errorLog(
      uri: err.requestOptions.uri,
      message: err.message,
      statusCode: err.response?.statusCode,
      body: err.response?.data,
      elapsed: _elapsed(err.requestOptions),
    );
    handler.next(err);
  }

  void request({
    required String method,
    required Uri uri,
    Map<String, dynamic>? headers,
    Object? body,
  }) {
    if (!enabled) return;
    _copyable(toCurl(method: method, uri: uri, headers: headers, body: body));
  }

  void responseLog({
    required Uri uri,
    int? statusCode,
    Object? body,
    Duration? elapsed,
  }) {
    if (!enabled) return;
    _copyable(toJsonLine(body));
  }

  void errorLog({
    required Uri uri,
    String? message,
    int? statusCode,
    Object? body,
    Duration? elapsed,
  }) {
    if (!enabled) return;
    if (body != null) {
      _copyable(toJsonLine(body));
      return;
    }
    if (message != null && message.isNotEmpty) {
      _copyable(_oneLine(message));
    }
  }

  String toCurl({
    required String method,
    required Uri uri,
    Map<String, dynamic>? headers,
    Object? body,
  }) {
    final parts = <String>["curl -s -X ${method.toUpperCase()} '$uri'"];
    final headerMap = <String, dynamic>{...?headers};
    headerMap.removeWhere(
      (key, value) => value == null || '$value'.trim().isEmpty,
    );
    for (final entry in headerMap.entries) {
      if (entry.key.toLowerCase() == 'content-length') continue;
      parts.add("-H '${entry.key}: ${entry.value}'");
    }
    if (body != null) {
      final encoded = _encodeBody(body).replaceAll("'", r"'\''");
      if (encoded.isNotEmpty) {
        parts.add("-d '$encoded'");
      }
    }
    return _oneLine(parts.join(' '));
  }

  String toJsonLine(Object? body) {
    if (body == null) return '<empty>';
    if (body is List<int>) return '<binary ${body.length} bytes>';
    try {
      return jsonEncode(body);
    } catch (_) {
      return _oneLine('$body');
    }
  }

  Duration? _elapsed(RequestOptions options) {
    final started = options.extra['_debugStartedAt'];
    if (started is! DateTime) return null;
    return DateTime.now().difference(started);
  }

  String _encodeBody(Object body) {
    if (body is FormData) {
      return '<multipart form-data ${body.files.length} file(s)>';
    }
    try {
      return jsonEncode(_sanitize(body));
    } catch (_) {
      return _truncate('$body');
    }
  }

  Object? _sanitize(Object? value) {
    if (value is Map) {
      return {
        for (final entry in value.entries)
          '${entry.key}': _sanitize(entry.value),
      };
    }
    if (value is List) {
      return value.map(_sanitize).toList();
    }
    if (value is String) {
      return _truncate(value);
    }
    return value;
  }

  String _truncate(String value) {
    if (value.length <= maxValueChars) return value;
    return '${value.substring(0, maxValueChars)}… (${value.length} chars)';
  }

  String _oneLine(String value) {
    return value.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  void _copyable(String value) {
    // print keeps a single terminal line so the log can be copied as-is.
    // ignore: avoid_print
    print(value);
  }
}
