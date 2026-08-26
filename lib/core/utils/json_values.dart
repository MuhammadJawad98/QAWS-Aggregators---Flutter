import 'dart:convert';

class JsonValues {
  JsonValues._();

  static Map<String, dynamic> unwrapRpc(dynamic decoded) {
    final root = asMap(decoded);
    if (root == null) return {};
    if (!root.containsKey('result')) return root;
    final result = root['result'];
    if (result == null || result == false) {
      return {
        'code': asIntOrNull(root['code']) ?? 204,
        if (root['message'] != null) 'message': root['message'],
      };
    }
    return asMap(result) ?? root;
  }

  static Map<String, dynamic>? asMap(dynamic value) {
    if (value == null || value == false) return null;
    if (value is Map<String, dynamic>) return value;
    if (value is Map) {
      return {
        for (final entry in value.entries) entry.key.toString(): entry.value,
      };
    }
    if (value is String && value.trim().isNotEmpty) {
      try {
        return asMap(jsonDecode(value));
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  static List<dynamic> asList(dynamic value) {
    if (value == null || value == false) return const [];
    if (value is List) return value;
    return const [];
  }

  static int asInt(dynamic value, {int fallback = 0}) {
    return asIntOrNull(value) ?? fallback;
  }

  static int? asIntOrNull(dynamic value) {
    if (value == null || value == false || value == '') return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value.trim());
    return null;
  }

  static double asDouble(dynamic value, {double fallback = 0}) {
    return asDoubleOrNull(value) ?? fallback;
  }

  static double? asDoubleOrNull(dynamic value) {
    if (value == null || value == false || value == '') return null;
    if (value is double) return value;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value.trim());
    return null;
  }

  static String asString(dynamic value, {String fallback = ''}) {
    return asStringOrNull(value) ?? fallback;
  }

  static String? asStringOrNull(dynamic value) {
    if (value == null || value == false) return null;
    final text = value.toString().trim();
    if (text.isEmpty || text.toLowerCase() == 'false') return null;
    return text;
  }

  static DateTime asDateTime(dynamic value) {
    return asDateTimeOrNull(value) ?? DateTime.fromMillisecondsSinceEpoch(0);
  }

  static DateTime? asDateTimeOrNull(dynamic value) {
    final raw = asStringOrNull(value);
    if (raw == null) return null;
    return DateTime.tryParse(raw.replaceFirst(' ', 'T')) ??
        DateTime.tryParse(raw);
  }
}
