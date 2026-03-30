import 'dart:io';

import 'package:args/args.dart';
import 'package:transaction_analyzer/transaction_analyzer.dart';

Future<void> main(List<String> arguments) async {
  final ArgParser parser = ArgParser()
    ..addOption('users', defaultsTo: 'users.json', help: 'Path to users.json')
    ..addOption('accounts',
        defaultsTo: 'accounts.json', help: 'Path to accounts.json')
    ..addOption('transactions',
        defaultsTo: 'transactions.json', help: 'Path to transactions.json')
    ..addOption('output', defaultsTo: 'report.json', help: 'Output report path')
    ..addOption('zscore', defaultsTo: '2.5', help: 'Z-score anomaly threshold')
    ..addOption('min-sample',
        defaultsTo: '5', help: 'Minimum samples per user for z-score')
    ..addFlag('help', abbr: 'h', negatable: false, help: 'Show usage');

  ArgResults args;
  try {
    args = parser.parse(arguments);
  } on FormatException catch (e) {
    stderr.writeln(e.message);
    stderr.writeln(parser.usage);
    exitCode = 64;
    return;
  }

  if (args['help'] as bool) {
    stdout.writeln('Transaction Analyzer CLI');
    stdout.writeln(parser.usage);
    return;
  }

  final double? zscore = double.tryParse(args['zscore'] as String);
  final int? minSample = int.tryParse(args['min-sample'] as String);
  if (zscore == null || minSample == null || minSample < 1) {
    stderr.writeln('Invalid --zscore or --min-sample argument.');
    exitCode = 64;
    return;
  }

  final AppConfig config = AppConfig(
    usersPath: args['users'] as String,
    accountsPath: args['accounts'] as String,
    transactionsPath: args['transactions'] as String,
    outputPath: args['output'] as String,
    zScoreThreshold: zscore,
    minSampleSize: minSample,
  );

  final TransactionAnalyzerApp app = TransactionAnalyzerApp();
  final int code = await app.run(config);
  if (code == 0) {
    stdout.writeln('Report generated: ${config.outputPath}');
  }
  exitCode = code;
}
