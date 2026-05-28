import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:pocketus_app/main.dart';
import 'package:pocketus_app/core/database/database_helper.dart';
import 'package:pocketus_app/models/wallet.dart';
import 'package:pocketus_app/models/transaction.dart';
import 'package:pocketus_app/models/budget.dart';
import 'package:pocketus_app/models/category.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    // Create a temporary directory for Hive database in tests
    tempDir = Directory.systemTemp.createTempSync('pocketus_test');
    Hive.init(tempDir.path);

    // Register Hive Adapters
    try {
      Hive.registerAdapter(WalletAdapter());
      Hive.registerAdapter(TransactionAdapter());
      Hive.registerAdapter(BudgetAdapter());
      Hive.registerAdapter(CategoryAdapter());
    } catch (_) {
      // Adapters might already be registered in test runs, ignore duplicate registrations
    }

    // Open boxes to provide clean instance contexts for tests
    await Hive.openBox<Wallet>(DatabaseHelper.walletBoxName);
    await Hive.openBox<Transaction>(DatabaseHelper.transactionBoxName);
    await Hive.openBox<Budget>(DatabaseHelper.budgetBoxName);
    await Hive.openBox<Category>(DatabaseHelper.categoryBoxName);
    await Hive.openBox(DatabaseHelper.settingsBoxName);
  });

  tearDown(() async {
    // Close Hive and clear the temp files
    await Hive.close();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  testWidgets('PocketUs splash screen smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const PocketUsApp());

    // Verify that our Splash Screen renders text 'PocketUs'.
    expect(find.text('PocketUs'), findsOneWidget);
  });
}
