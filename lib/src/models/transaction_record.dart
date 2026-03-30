class TransactionRecord {
  TransactionRecord({
    required this.id,
    required this.accountId,
    required this.userId,
    required this.amount,
    required this.currency,
    required this.type,
    required this.timestamp,
  });

  final String id;
  final String accountId;
  final String userId;
  final double amount;
  final String currency;
  final String type;
  final DateTime timestamp;

  factory TransactionRecord.fromJson(Map<String, dynamic> json) {
    final dynamic rawId = json['id'];
    final dynamic rawAccountId = json['accountId'];
    final dynamic rawUserId = json['userId'];
    final dynamic rawCurrency = json['currency'];
    final dynamic rawType = json['type'];
    final dynamic rawAmount = json['amount'];
    final dynamic rawTimestamp = json['timestamp'];

    if (rawId is! String || rawId.trim().isEmpty) {
      throw const FormatException('Invalid transaction id');
    }
    if (rawAccountId is! String || rawAccountId.trim().isEmpty) {
      throw const FormatException('Invalid transaction accountId');
    }
    if (rawUserId is! String || rawUserId.trim().isEmpty) {
      throw const FormatException('Invalid transaction userId');
    }
    if (rawCurrency is! String || rawCurrency.trim().isEmpty) {
      throw const FormatException('Invalid transaction currency');
    }
    if (rawType is! String || rawType.trim().isEmpty) {
      throw const FormatException('Invalid transaction type');
    }

    final double? amount = _asDouble(rawAmount);
    if (amount == null) {
      throw const FormatException('Invalid transaction amount');
    }

    DateTime timestamp;
    if (rawTimestamp is String) {
      final DateTime? parsed = DateTime.tryParse(rawTimestamp);
      if (parsed == null) {
        throw const FormatException('Invalid transaction timestamp');
      }
      timestamp = parsed.toUtc();
    } else {
      throw const FormatException('Invalid transaction timestamp');
    }

    return TransactionRecord(
      id: rawId.trim(),
      accountId: rawAccountId.trim(),
      userId: rawUserId.trim(),
      amount: amount,
      currency: rawCurrency.trim(),
      type: rawType.trim(),
      timestamp: timestamp,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'accountId': accountId,
      'userId': userId,
      'amount': amount,
      'currency': currency,
      'type': type,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  static double? _asDouble(dynamic value) {
    if (value is int) return value.toDouble();
    if (value is double) return value;
    if (value is String) return double.tryParse(value);
    return null;
  }
}
