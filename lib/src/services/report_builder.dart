import '../models/analysis_report.dart';
import '../models/validation_error.dart';

class ReportBuilder {
  AnalysisReport build({
    required EntityStats users,
    required EntityStats accounts,
    required EntityStats transactions,
    required List<UnusualTransactionEntry> unusualTransactions,
    required Map<String, double> totalsByUser,
    required List<RiskEntity> highRiskUsers,
    required List<RiskEntity> highRiskAccounts,
    required List<ValidationError> errors,
  }) {
    final List<UserTotal> totals = totalsByUser.entries
        .map((MapEntry<String, double> item) =>
            UserTotal(userId: item.key, totalAmount: item.value))
        .toList()
      ..sort((UserTotal a, UserTotal b) => b.totalAmount.compareTo(a.totalAmount));

    return AnalysisReport(
      generatedAt: DateTime.now().toUtc(),
      users: users,
      accounts: accounts,
      transactions: transactions,
      unusualTransactions: List<UnusualTransactionEntry>.from(unusualTransactions),
      totalsByUser: totals,
      highRiskUsers: List<RiskEntity>.from(highRiskUsers),
      highRiskAccounts: List<RiskEntity>.from(highRiskAccounts),
      errors: List<ValidationError>.from(errors),
    );
  }
}
