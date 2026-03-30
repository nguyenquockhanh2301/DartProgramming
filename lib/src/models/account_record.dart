class AccountRecord {
  AccountRecord({
    required this.id,
    required this.userId,
    required this.type,
    required this.balance,
  });

  final String id;
  final String userId;
  final String type;
  final double balance;

  factory AccountRecord.fromJson(Map<String, dynamic> json) {
    final dynamic rawId = json['id'];
    final dynamic rawUserId = json['userId'];
    final dynamic rawType = json['type'];
    final dynamic rawBalance = json['balance'];

    if (rawId is! String || rawId.trim().isEmpty) {
      throw const FormatException('Invalid account id');
    }
    if (rawUserId is! String || rawUserId.trim().isEmpty) {
      throw const FormatException('Invalid account userId');
    }
    if (rawType is! String || rawType.trim().isEmpty) {
      throw const FormatException('Invalid account type');
    }

    final double? balance = _asDouble(rawBalance);
    if (balance == null) {
      throw const FormatException('Invalid account balance');
    }

    return AccountRecord(
      id: rawId.trim(),
      userId: rawUserId.trim(),
      type: rawType.trim(),
      balance: balance,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'userId': userId,
      'type': type,
      'balance': balance,
    };
  }

  static double? _asDouble(dynamic value) {
    if (value is int) return value.toDouble();
    if (value is double) return value;
    if (value is String) return double.tryParse(value);
    return null;
  }
}
