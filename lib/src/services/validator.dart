import '../models/account_record.dart';
import '../models/transaction_record.dart';
import '../models/user_record.dart';
import '../models/validation_error.dart';

class EntityValidationResult<T> {
  EntityValidationResult({
    required this.validRecords,
    required this.invalidCount,
    required this.errors,
  });

  final List<T> validRecords;
  final int invalidCount;
  final List<ValidationError> errors;
}

class Validator {
  EntityValidationResult<UserRecord> validateUsers(List<UserRecord> users) {
    final List<UserRecord> valid = <UserRecord>[];
    final List<ValidationError> errors = <ValidationError>[];
    final Set<String> seen = <String>{};
    int invalidCount = 0;

    for (final UserRecord user in users) {
      if (!seen.add(user.id)) {
        invalidCount++;
        errors.add(ValidationError(
          code: 'DUPLICATE_ID',
          entityType: 'user',
          entityId: user.id,
          field: 'id',
          message: 'Duplicate user id',
        ));
        continue;
      }

      if (user.name.trim().isEmpty) {
        invalidCount++;
        errors.add(ValidationError(
          code: 'EMPTY_FIELD',
          entityType: 'user',
          entityId: user.id,
          field: 'name',
          message: 'User name cannot be empty',
        ));
        continue;
      }

      if (user.email != null && user.email!.isNotEmpty && !user.email!.contains('@')) {
        invalidCount++;
        errors.add(ValidationError(
          code: 'INVALID_FORMAT',
          entityType: 'user',
          entityId: user.id,
          field: 'email',
          message: 'User email must contain @',
        ));
        continue;
      }

      valid.add(user);
    }

    return EntityValidationResult<UserRecord>(
      validRecords: valid,
      invalidCount: invalidCount,
      errors: errors,
    );
  }

  EntityValidationResult<AccountRecord> validateAccounts(
    List<AccountRecord> accounts,
    Set<String> userIds,
  ) {
    final List<AccountRecord> valid = <AccountRecord>[];
    final List<ValidationError> errors = <ValidationError>[];
    final Set<String> seen = <String>{};
    int invalidCount = 0;

    for (final AccountRecord account in accounts) {
      if (!seen.add(account.id)) {
        invalidCount++;
        errors.add(ValidationError(
          code: 'DUPLICATE_ID',
          entityType: 'account',
          entityId: account.id,
          field: 'id',
          message: 'Duplicate account id',
        ));
        continue;
      }

      if (!userIds.contains(account.userId)) {
        invalidCount++;
        errors.add(ValidationError(
          code: 'MISSING_REFERENCE',
          entityType: 'account',
          entityId: account.id,
          field: 'userId',
          message: 'Account references non-existent user',
        ));
        continue;
      }

      if (!account.balance.isFinite) {
        invalidCount++;
        errors.add(ValidationError(
          code: 'INVALID_VALUE',
          entityType: 'account',
          entityId: account.id,
          field: 'balance',
          message: 'Account balance must be finite',
        ));
        continue;
      }

      valid.add(account);
    }

    return EntityValidationResult<AccountRecord>(
      validRecords: valid,
      invalidCount: invalidCount,
      errors: errors,
    );
  }

  EntityValidationResult<TransactionRecord> validateTransactions(
    List<TransactionRecord> transactions,
    Set<String> userIds,
    Set<String> accountIds,
  ) {
    final List<TransactionRecord> valid = <TransactionRecord>[];
    final List<ValidationError> errors = <ValidationError>[];
    final Set<String> seen = <String>{};
    int invalidCount = 0;

    for (final TransactionRecord transaction in transactions) {
      if (!seen.add(transaction.id)) {
        invalidCount++;
        errors.add(ValidationError(
          code: 'DUPLICATE_ID',
          entityType: 'transaction',
          entityId: transaction.id,
          field: 'id',
          message: 'Duplicate transaction id',
        ));
        continue;
      }

      if (!userIds.contains(transaction.userId)) {
        invalidCount++;
        errors.add(ValidationError(
          code: 'MISSING_REFERENCE',
          entityType: 'transaction',
          entityId: transaction.id,
          field: 'userId',
          message: 'Transaction references non-existent user',
        ));
        continue;
      }

      if (!accountIds.contains(transaction.accountId)) {
        invalidCount++;
        errors.add(ValidationError(
          code: 'MISSING_REFERENCE',
          entityType: 'transaction',
          entityId: transaction.id,
          field: 'accountId',
          message: 'Transaction references non-existent account',
        ));
        continue;
      }

      if (!transaction.amount.isFinite || transaction.amount <= 0) {
        invalidCount++;
        errors.add(ValidationError(
          code: 'INVALID_VALUE',
          entityType: 'transaction',
          entityId: transaction.id,
          field: 'amount',
          message: 'Transaction amount must be a positive finite number',
        ));
        continue;
      }

      valid.add(transaction);
    }

    return EntityValidationResult<TransactionRecord>(
      validRecords: valid,
      invalidCount: invalidCount,
      errors: errors,
    );
  }
}
