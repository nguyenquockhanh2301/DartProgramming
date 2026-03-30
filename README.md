## Requirements

- Dart SDK 3.3+

Check version:

```powershell
dart --version
```

## Quick Start

1. Install dependencies:

```powershell
dart pub get
```

2. Run tests:

```powershell
dart test
```

3. Run the app with sample data:

```powershell
dart run bin/main.dart --users test/fixtures/users.json --accounts test/fixtures/accounts.json --transactions test/fixtures/transactions.json --output report.json --zscore 2.5 --min-sample 5
```

4. Open generated report:

- [report.json](report.json)
