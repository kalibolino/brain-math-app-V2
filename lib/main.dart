import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/progress_store.dart';
import 'core/theme.dart';
import 'localization/app_strings.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = ProgressStore();
  await store.load();
  runApp(
    ChangeNotifierProvider<ProgressStore>.value(
      value: store,
      child: const BrainGamesApp(),
    ),
  );
}

class BrainGamesApp extends StatelessWidget {
  const BrainGamesApp({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<ProgressStore>();
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: store.s.t('app_title'),
      // Changing the locale flips Arabic to RTL and French / English to LTR.
      locale: Locale(store.lang),
      supportedLocales: AppStrings.supported,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: buildTheme(),
      home: const HomeScreen(),
    );
  }
}
