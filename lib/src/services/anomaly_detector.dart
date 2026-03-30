import 'dart:math';

import 'package:collection/collection.dart';

import '../models/analysis_report.dart';
import '../models/transaction_record.dart';

class AnomalyConfig {
  const AnomalyConfig({
    this.zScoreThreshold = 2.5,
    this.minSampleSize = 5,
  });

  final double zScoreThreshold;
  final int minSampleSize;
}

class AnomalyDetectionResult {
  AnomalyDetectionResult({
    required this.unusualTransactions,
    required this.highRiskUsers,
    required this.highRiskAccounts,
  });

  final List<UnusualTransactionEntry> unusualTransactions;
  final List<RiskEntity> highRiskUsers;
  final List<RiskEntity> highRiskAccounts;
}

class AnomalyDetector {
  AnomalyDetectionResult detect(
    List<TransactionRecord> transactions, {
    AnomalyConfig config = const AnomalyConfig(),
  }) {
    final List<UnusualTransactionEntry> unusual = <UnusualTransactionEntry>[];

    final Map<String, List<TransactionRecord>> byUser =
        groupBy(transactions, (TransactionRecord tx) => tx.userId);

    for (final MapEntry<String, List<TransactionRecord>> entry in byUser.entries) {
      final List<TransactionRecord> userTransactions = entry.value;
      if (userTransactions.length < config.minSampleSize) {
        continue;
      }

      final double mean = userTransactions
              .map((TransactionRecord tx) => tx.amount)
              .reduce((double a, double b) => a + b) /
          userTransactions.length;

      final double variance = userTransactions
              .map((TransactionRecord tx) => pow(tx.amount - mean, 2).toDouble())
              .reduce((double a, double b) => a + b) /
          userTransactions.length;
      final double std = sqrt(variance);

      if (std == 0) {
        continue;
      }

      for (final TransactionRecord tx in userTransactions) {
        final double zScore = (tx.amount - mean) / std;
        if (zScore >= config.zScoreThreshold) {
          unusual.add(UnusualTransactionEntry(
            transactionId: tx.id,
            userId: tx.userId,
            accountId: tx.accountId,
            amount: tx.amount,
            zScore: zScore,
            reasons: <String>['z_score_threshold_exceeded'],
          ));
        }
      }
    }

    unusual.sort(
      (UnusualTransactionEntry a, UnusualTransactionEntry b) =>
          b.zScore.compareTo(a.zScore),
    );

    final List<RiskEntity> users = _riskFromUnusual(unusual, 'user');
    final List<RiskEntity> accounts = _riskFromUnusual(unusual, 'account');

    return AnomalyDetectionResult(
      unusualTransactions: unusual,
      highRiskUsers: users,
      highRiskAccounts: accounts,
    );
  }

  List<RiskEntity> _riskFromUnusual(
    List<UnusualTransactionEntry> unusual,
    String entityType,
  ) {
    final Map<String, int> countById = <String, int>{};
    final Map<String, double> amountById = <String, double>{};

    for (final UnusualTransactionEntry item in unusual) {
      final String id = entityType == 'user' ? item.userId : item.accountId;
      countById[id] = (countById[id] ?? 0) + 1;
      amountById[id] = (amountById[id] ?? 0) + item.amount;
    }

    final List<RiskEntity> out = <RiskEntity>[];
    for (final String id in countById.keys) {
      final int anomalyCount = countById[id] ?? 0;
      final double totalAmount = amountById[id] ?? 0;
      final double score = (anomalyCount * 1.5) + log(totalAmount + 1);
      out.add(RiskEntity(
        entityType: entityType,
        id: id,
        score: score,
        anomalyCount: anomalyCount,
        totalAnomalyAmount: totalAmount,
      ));
    }

    out.sort((RiskEntity a, RiskEntity b) => b.score.compareTo(a.score));
    return out;
  }
}
