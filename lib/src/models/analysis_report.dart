import 'validation_error.dart';

class EntityStats {
  EntityStats({required this.validCount, required this.invalidCount});

  final int validCount;
  final int invalidCount;

  factory EntityStats.fromJson(Map<String, dynamic> json) {
    return EntityStats(
      validCount: json['validCount'] as int,
      invalidCount: json['invalidCount'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'validCount': validCount,
      'invalidCount': invalidCount,
    };
  }
}

class UserTotal {
  UserTotal({required this.userId, required this.totalAmount});

  final String userId;
  final double totalAmount;

  factory UserTotal.fromJson(Map<String, dynamic> json) {
    return UserTotal(
      userId: json['userId'] as String,
      totalAmount: (json['totalAmount'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'userId': userId,
      'totalAmount': totalAmount,
    };
  }
}

class UnusualTransactionEntry {
  UnusualTransactionEntry({
    required this.transactionId,
    required this.userId,
    required this.accountId,
    required this.amount,
    required this.zScore,
    required this.reasons,
  });

  final String transactionId;
  final String userId;
  final String accountId;
  final double amount;
  final double zScore;
  final List<String> reasons;

  factory UnusualTransactionEntry.fromJson(Map<String, dynamic> json) {
    return UnusualTransactionEntry(
      transactionId: json['transactionId'] as String,
      userId: json['userId'] as String,
      accountId: json['accountId'] as String,
      amount: (json['amount'] as num).toDouble(),
      zScore: (json['zScore'] as num).toDouble(),
      reasons: (json['reasons'] as List<dynamic>).cast<String>(),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'transactionId': transactionId,
      'userId': userId,
      'accountId': accountId,
      'amount': amount,
      'zScore': zScore,
      'reasons': reasons,
    };
  }
}

class RiskEntity {
  RiskEntity({
    required this.entityType,
    required this.id,
    required this.score,
    required this.anomalyCount,
    required this.totalAnomalyAmount,
  });

  final String entityType;
  final String id;
  final double score;
  final int anomalyCount;
  final double totalAnomalyAmount;

  factory RiskEntity.fromJson(Map<String, dynamic> json) {
    return RiskEntity(
      entityType: json['entityType'] as String,
      id: json['id'] as String,
      score: (json['score'] as num).toDouble(),
      anomalyCount: json['anomalyCount'] as int,
      totalAnomalyAmount: (json['totalAnomalyAmount'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'entityType': entityType,
      'id': id,
      'score': score,
      'anomalyCount': anomalyCount,
      'totalAnomalyAmount': totalAnomalyAmount,
    };
  }
}

class AnalysisReport {
  AnalysisReport({
    required this.generatedAt,
    required this.users,
    required this.accounts,
    required this.transactions,
    required this.unusualTransactions,
    required this.totalsByUser,
    required this.highRiskUsers,
    required this.highRiskAccounts,
    required this.errors,
  });

  final DateTime generatedAt;
  final EntityStats users;
  final EntityStats accounts;
  final EntityStats transactions;
  final List<UnusualTransactionEntry> unusualTransactions;
  final List<UserTotal> totalsByUser;
  final List<RiskEntity> highRiskUsers;
  final List<RiskEntity> highRiskAccounts;
  final List<ValidationError> errors;

  factory AnalysisReport.fromJson(Map<String, dynamic> json) {
    return AnalysisReport(
      generatedAt: DateTime.parse(json['generatedAt'] as String).toUtc(),
      users: EntityStats.fromJson(json['users'] as Map<String, dynamic>),
      accounts: EntityStats.fromJson(json['accounts'] as Map<String, dynamic>),
      transactions:
          EntityStats.fromJson(json['transactions'] as Map<String, dynamic>),
      unusualTransactions: (json['unusualTransactions'] as List<dynamic>)
          .map((dynamic item) =>
              UnusualTransactionEntry.fromJson(item as Map<String, dynamic>))
          .toList(),
      totalsByUser: (json['totalsByUser'] as List<dynamic>)
          .map((dynamic item) => UserTotal.fromJson(item as Map<String, dynamic>))
          .toList(),
      highRiskUsers: (json['highRiskUsers'] as List<dynamic>)
          .map((dynamic item) => RiskEntity.fromJson(item as Map<String, dynamic>))
          .toList(),
      highRiskAccounts: (json['highRiskAccounts'] as List<dynamic>)
          .map((dynamic item) => RiskEntity.fromJson(item as Map<String, dynamic>))
          .toList(),
      errors: (json['errors'] as List<dynamic>)
          .map((dynamic item) => ValidationError.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'generatedAt': generatedAt.toUtc().toIso8601String(),
      'users': users.toJson(),
      'accounts': accounts.toJson(),
      'transactions': transactions.toJson(),
      'unusualTransactions': unusualTransactions
          .map((UnusualTransactionEntry item) => item.toJson())
          .toList(),
      'totalsByUser':
          totalsByUser.map((UserTotal item) => item.toJson()).toList(),
      'highRiskUsers':
          highRiskUsers.map((RiskEntity item) => item.toJson()).toList(),
      'highRiskAccounts':
          highRiskAccounts.map((RiskEntity item) => item.toJson()).toList(),
      'errors': errors.map((ValidationError item) => item.toJson()).toList(),
    };
  }
}
