import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:transaction_analyzer/transaction_analyzer.dart';

void main() {
  test('generates report with unusual transaction and validation errors', () async {
    final Directory temp = await Directory.systemTemp.createTemp('tx-analyzer-test-');

    final String usersPath = '${temp.path}/users.json';
    final String accountsPath = '${temp.path}/accounts.json';
    final String transactionsPath = '${temp.path}/transactions.json';
    final String outputPath = '${temp.path}/report.json';

    await File(usersPath).writeAsString(jsonEncode(<Map<String, dynamic>>[
      <String, dynamic>{'id': 'u1', 'name': 'Alice', 'email': 'alice@example.com'},
      <String, dynamic>{'id': 'u2', 'name': 'Bob', 'email': 'bob@example.com'},
    ]));

    await File(accountsPath).writeAsString(jsonEncode(<Map<String, dynamic>>[
      <String, dynamic>{'id': 'a1', 'userId': 'u1', 'type': 'checking', 'balance': 1000},
      <String, dynamic>{'id': 'a2', 'userId': 'u2', 'type': 'checking', 'balance': 1000},
    ]));

    await File(transactionsPath).writeAsString(jsonEncode(<Map<String, dynamic>>[
      <String, dynamic>{'id': 't1', 'accountId': 'a1', 'userId': 'u1', 'amount': 100, 'currency': 'USD', 'type': 'debit', 'timestamp': '2026-01-01T00:00:00Z'},
      <String, dynamic>{'id': 't2', 'accountId': 'a1', 'userId': 'u1', 'amount': 120, 'currency': 'USD', 'type': 'debit', 'timestamp': '2026-01-02T00:00:00Z'},
      <String, dynamic>{'id': 't3', 'accountId': 'a1', 'userId': 'u1', 'amount': 110, 'currency': 'USD', 'type': 'debit', 'timestamp': '2026-01-03T00:00:00Z'},
      <String, dynamic>{'id': 't4', 'accountId': 'a1', 'userId': 'u1', 'amount': 130, 'currency': 'USD', 'type': 'debit', 'timestamp': '2026-01-04T00:00:00Z'},
      <String, dynamic>{'id': 't5', 'accountId': 'a1', 'userId': 'u1', 'amount': 140, 'currency': 'USD', 'type': 'debit', 'timestamp': '2026-01-05T00:00:00Z'},
      <String, dynamic>{'id': 't6', 'accountId': 'a1', 'userId': 'u1', 'amount': 1000, 'currency': 'USD', 'type': 'debit', 'timestamp': '2026-01-06T00:00:00Z'},
      <String, dynamic>{'id': 'bad', 'accountId': 'missing', 'userId': 'u2', 'amount': 50, 'currency': 'USD', 'type': 'debit', 'timestamp': '2026-01-07T00:00:00Z'},
    ]));

    final TransactionAnalyzerApp app = TransactionAnalyzerApp();
    final int code = await app.run(AppConfig(
      usersPath: usersPath,
      accountsPath: accountsPath,
      transactionsPath: transactionsPath,
      outputPath: outputPath,
      zScoreThreshold: 2.0,
      minSampleSize: 5,
    ));

    expect(code, 0);

    final Map<String, dynamic> reportJson =
        jsonDecode(await File(outputPath).readAsString()) as Map<String, dynamic>;
    final AnalysisReport report = AnalysisReport.fromJson(reportJson);

    expect(report.transactions.invalidCount, greaterThan(0));
    expect(report.unusualTransactions.isNotEmpty, isTrue);
    expect(report.highRiskUsers.isNotEmpty, isTrue);
  });
}
