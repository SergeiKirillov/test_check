import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:test_check/l10n/app_localizations_en.dart';

import 'l10n/app_localizations.dart';
import 'screens/home_scrren.dart';

//import 'screens/about_screen.dart';

void main() {
  runApp(const TestCheckApp());
}

class TestCheckApp extends StatelessWidget {
  const TestCheckApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('ru')],
      locale: const Locale('ru'),
      home: const HomeScreen(),
    );
  }
}
