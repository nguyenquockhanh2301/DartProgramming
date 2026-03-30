class ValidationError {
  ValidationError({
    required this.code,
    required this.entityType,
    required this.message,
    this.entityId,
    this.field,
    this.source,
  });

  final String code;
  final String entityType;
  final String message;
  final String? entityId;
  final String? field;
  final String? source;

  factory ValidationError.fromJson(Map<String, dynamic> json) {
    return ValidationError(
      code: json['code'] as String,
      entityType: json['entityType'] as String,
      message: json['message'] as String,
      entityId: json['entityId'] as String?,
      field: json['field'] as String?,
      source: json['source'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'code': code,
      'entityType': entityType,
      'entityId': entityId,
      'field': field,
      'message': message,
      'source': source,
    };
  }
}
