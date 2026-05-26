import 'dart:convert';

import 'extractor.dart';

class JsonPathExtractor implements Extractor {
  @override
  String? extract(String rawData, String expression) {
    final json = jsonDecode(rawData);
    return _evaluate(json, expression);
  }

  String? _evaluate(dynamic data, String expression) {
    var trimmed = expression.trim();
    if (trimmed.startsWith(r'$.')) {
      trimmed = trimmed.substring(2);
    } else if (trimmed.startsWith('.')) {
      trimmed = trimmed.substring(1);
    }

    final parts = trimmed.split('.');
    var current = data;

    for (final part in parts) {
      if (part.isEmpty) continue;

      if (current is Map<String, dynamic>) {
        current = current[part];
      } else if (current is List) {
        final index = int.tryParse(part);
        if (index != null && index >= 0 && index < current.length) {
          current = current[index];
        } else if (part == 'last') {
          current = current.isNotEmpty ? current.last : null;
        } else if (part == 'first') {
          current = current.isNotEmpty ? current.first : null;
        } else {
          return null;
        }
      } else {
        return null;
      }

      if (current == null) return null;
    }

    return current?.toString();
  }
}
