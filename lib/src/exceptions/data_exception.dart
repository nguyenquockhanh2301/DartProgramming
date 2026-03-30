class DataException implements Exception {
  DataException({required this.message, required this.filePath});

  final String message;
  final String filePath;

  @override
  String toString() => 'DataException($filePath): $message';
}

class DataFileReadException extends DataException {
  DataFileReadException({required super.message, required super.filePath});
}

class DataJsonDecodeException extends DataException {
  DataJsonDecodeException({required super.message, required super.filePath});
}
