import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'core/database/database_helper.dart';
import 'core/theme/app_theme.dart';
import 'providers/finance_provider.dart';
import 'providers/settings_provider.dart';
import 'views/splash/splash_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Date Formatting for Indonesian Locale
  await initializeDateFormatting('id_ID', null);
  
  // Initialize Hive Local Database
  await DatabaseHelper.init();
  
  runApp(const PocketUsApp());
}

class PocketUsApp extends StatelessWidget {
  const PocketUsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) => FinanceProvider()..init()..seedInitialDemoData(),
        ),
        ChangeNotifierProvider(
          create: (context) => SettingsProvider()..init(),
        ),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settingsProvider, child) {
          return MaterialApp(
            title: 'PocketUs',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: settingsProvider.activeThemeMode,
            home: const SplashView(),
          );
        },
      ),
    );
  }
}
