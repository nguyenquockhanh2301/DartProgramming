import 'dart:convert';
import 'dart:io';

import '../exceptions/data_exception.dart';

class JsonLoader {
  Future<List<Map<String, dynamic>>> loadEntityList({
    required String filePath,
    required String entityKey,
  }) async {
    final File file = File(filePath);
    String raw;
    try {
      raw = await file.readAsString();
    } on Object catch (e) {
      throw DataFileReadException(
        message: 'Could not read file: $e',
        filePath: filePath,
      );
    }

    dynamic decoded;
    try {
      decoded = jsonDecode(raw);
    } on Object catch (e) {
      throw DataJsonDecodeException(
        message: 'Invalid JSON: $e',
        filePath: filePath,
      );
    }

    final List<dynamic> dataList = _extractList(decoded, entityKey, filePath);
    final List<Map<String, dynamic>> out = <Map<String, dynamic>>[];
    for (final dynamic item in dataList) {
      if (item is Map<String, dynamic>) {
        out.add(item);
      } else if (item is Map) {
        out.add(item.cast<String, dynamic>());
      } else {
        throw DataJsonDecodeException(
          message: 'Array item is not an object for key $entityKey',
          filePath: filePath,
        );
      }
    }
    return out;
  }

  List<dynamic> _extractList(dynamic decoded, String entityKey, String filePath) {
    if (decoded is List<dynamic>) {
      return decoded;
    }

    if (decoded is Map<String, dynamic>) {
      final dynamic exact = decoded[entityKey];
      if (exact is List<dynamic>) {
        return exact;
      }

      final String plural = '${entityKey}s';
      final dynamic pluralValue = decoded[plural];
      if (pluralValue is List<dynamic>) {
        return pluralValue;
      }

      throw DataJsonDecodeException(
        message: 'Expected array at top-level or under key $entityKey/$plural',
        filePath: filePath,
      );
    }

    throw DataJsonDecodeException(
      message: 'Expected top-level array or object',
      filePath: filePath,
    );
  }
}
