import 'dart:convert';
import 'dart:io';

import '../exceptions/data_exception.dart';
import '../models/account_record.dart';
import '../models/analysis_report.dart';
import '../models/transaction_record.dart';
import '../models/user_record.dart';
import '../models/validation_error.dart';
import 'anomaly_detector.dart';
import 'json_loader.dart';
import 'report_builder.dart';
import 'validator.dart';

class AppConfig {
  AppConfig({
    required this.usersPath,
    required this.accountsPath,
    required this.transactionsPath,
    required this.outputPath,
    this.zScoreThreshold = 2.5,
    this.minSampleSize = 5,
  });

  final String usersPath;
  final String accountsPath;
  final String transactionsPath;
  final String outputPath;
  final double zScoreThreshold;
  final int minSampleSize;
}

class TransactionAnalyzerApp {
  TransactionAnalyzerApp({
    JsonLoader? loader,
    Validator? validator,
    AnomalyDetector? detector,
    ReportBuilder? reportBuilder,
  })  : _loader = loader ?? JsonLoader(),
        _validator = validator ?? Validator(),
        _detector = detector ?? AnomalyDetector(),
        _reportBuilder = reportBuilder ?? ReportBuilder();

  final JsonLoader _loader;
  final Validator _validator;
  final AnomalyDetector _detector;
  final ReportBuilder _reportBuilder;

  Future<int> run(AppConfig config) async {
    final List<ValidationError> errors = <ValidationError>[];

    final List<Map<String, dynamic>> userJson = await _safeLoad(
      filePath: config.usersPath,
      entityKey: 'users',
      entityType: 'user',
      errors: errors,
    );
    final _ParseResult<UserRecord> parsedUsers = _parseRecords<UserRecord>(
      input: userJson,
      entityType: 'user',
      source: config.usersPath,
      parser: UserRecord.fromJson,
      errors: errors,
    );

    final List<Map<String, dynamic>> accountJson = await _safeLoad(
      filePath: config.accountsPath,
      entityKey: 'accounts',
      entityType: 'account',
      errors: errors,
    );
    final _ParseResult<AccountRecord> parsedAccounts = _parseRecords<AccountRecord>(
      input: accountJson,
      entityType: 'account',
      source: config.accountsPath,
      parser: AccountRecord.fromJson,
      errors: errors,
    );

    final List<Map<String, dynamic>> transactionJson = await _safeLoad(
      filePath: config.transactionsPath,
      entityKey: 'transactions',
      entityType: 'transaction',
      errors: errors,
    );
    final _ParseResult<TransactionRecord> parsedTransactions =
        _parseRecords<TransactionRecord>(
      input: transactionJson,
      entityType: 'transaction',
      source: config.transactionsPath,
      parser: TransactionRecord.fromJson,
      errors: errors,
    );

    final EntityValidationResult<UserRecord> usersResult =
        _validator.validateUsers(parsedUsers.records);
    errors.addAll(usersResult.errors);

    final Set<String> validUserIds =
        usersResult.validRecords.map((UserRecord user) => user.id).toSet();

    final EntityValidationResult<AccountRecord> accountsResult =
        _validator.validateAccounts(parsedAccounts.records, validUserIds);
    errors.addAll(accountsResult.errors);

    final Set<String> validAccountIds =
        accountsResult.validRecords.map((AccountRecord account) => account.id).toSet();

    final EntityValidationResult<TransactionRecord> transactionsResult =
        _validator.validateTransactions(
      parsedTransactions.records,
      validUserIds,
      validAccountIds,
    );
    errors.addAll(transactionsResult.errors);

    final AnomalyDetectionResult anomalyResult = _detector.detect(
      transactionsResult.validRecords,
      config: AnomalyConfig(
        zScoreThreshold: config.zScoreThreshold,
        minSampleSize: config.minSampleSize,
      ),
    );

    final Map<String, double> totalsByUser = <String, double>{};
    for (final TransactionRecord tx in transactionsResult.validRecords) {
      totalsByUser[tx.userId] = (totalsByUser[tx.userId] ?? 0) + tx.amount;
    }

    final AnalysisReport report = _reportBuilder.build(
      users: EntityStats(
        validCount: usersResult.validRecords.length,
        invalidCount: parsedUsers.invalidCount + usersResult.invalidCount,
      ),
      accounts: EntityStats(
        validCount: accountsResult.validRecords.length,
        invalidCount: parsedAccounts.invalidCount + accountsResult.invalidCount,
      ),
      transactions: EntityStats(
        validCount: transactionsResult.validRecords.length,
        invalidCount: parsedTransactions.invalidCount + transactionsResult.invalidCount,
      ),
      unusualTransactions: anomalyResult.unusualTransactions,
      totalsByUser: totalsByUser,
      highRiskUsers: anomalyResult.highRiskUsers,
      highRiskAccounts: anomalyResult.highRiskAccounts,
      errors: errors,
    );

    try {
      final String content =
          const JsonEncoder.withIndent('  ').convert(report.toJson());
      await File(config.outputPath).writeAsString(content);
      return 0;
    } on Object catch (e) {
      stderr.writeln('Failed to write report file: $e');
      return 1;
    }
  }

  Future<List<Map<String, dynamic>>> _safeLoad({
    required String filePath,
    required String entityKey,
    required String entityType,
    required List<ValidationError> errors,
  }) async {
    try {
      return await _loader.loadEntityList(filePath: filePath, entityKey: entityKey);
    } on DataFileReadException catch (e) {
      errors.add(ValidationError(
        code: 'FILE_READ_ERROR',
        entityType: entityType,
        source: filePath,
        message: e.message,
      ));
    } on DataJsonDecodeException catch (e) {
      errors.add(ValidationError(
        code: 'JSON_DECODE_ERROR',
        entityType: entityType,
        source: filePath,
        message: e.message,
      ));
    }
    return <Map<String, dynamic>>[];
  }

  _ParseResult<T> _parseRecords<T>({
    required List<Map<String, dynamic>> input,
    required String entityType,
    required String source,
    required T Function(Map<String, dynamic>) parser,
    required List<ValidationError> errors,
  }) {
    final List<T> records = <T>[];
    int invalidCount = 0;

    for (int i = 0; i < input.length; i++) {
      final Map<String, dynamic> json = input[i];
      try {
        records.add(parser(json));
      } on FormatException catch (e) {
        invalidCount++;
        errors.add(ValidationError(
          code: 'PARSE_ERROR',
          entityType: entityType,
          source: source,
          field: 'index:$i',
          message: e.message,
        ));
      } on Object catch (e) {
        invalidCount++;
        errors.add(ValidationError(
          code: 'PARSE_ERROR',
          entityType: entityType,
          source: source,
          field: 'index:$i',
          message: 'Unexpected parse failure: $e',
        ));
      }
    }

    return _ParseResult<T>(records: records, invalidCount: invalidCount);
  }
}

class _ParseResult<T> {
  _ParseResult({required this.records, required this.invalidCount});

  final List<T> records;
  final int invalidCount;
}
