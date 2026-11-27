import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/store.dart';
import 'core/theme.dart';
import 'screens/splash.dart';

class AgriVisionApp extends StatelessWidget {
  const AgriVisionApp({super.key});
  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    final mode = {'light': ThemeMode.light, 'dark': ThemeMode.dark}[s.settings.themeMode] ?? ThemeMode.system;
    return MaterialApp(
      title: 'AgriVision',
      debugShowCheckedModeBanner: false,
      locale: Locale(s.settings.lang),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: mode,
      builder: (ctx, child) => MediaQuery(
        data: MediaQuery.of(ctx).copyWith(textScaler: TextScaler.linear(s.settings.textScale)),
        child: child!,
      ),
      home: const SplashScreen(),
    );
  }
}
