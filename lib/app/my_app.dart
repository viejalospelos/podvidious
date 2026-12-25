import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:podvidious/app/generated/translations.g.dart';
import 'package:podvidious/app/application/models/appearance.dart';
import 'package:podvidious/app/presentation/global/controllers/settings/settings_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:podvidious/app/presentation/routes/app_router.dart';

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (mode, seedColor) = ref.watch(
      settingsControllerProvider.select(
        (settings) => (settings.themeMode, settings.seedColor),
      ),
    );
    final seed = Color(seedColor);

    return MaterialApp.router(
      title: 'Podvidious',
      locale: TranslationProvider.of(context).flutterLocale,
      supportedLocales: AppLocaleUtils.supportedLocales,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: seed),
      darkTheme: ThemeData(colorSchemeSeed: seed, brightness: Brightness.dark),
      themeMode: switch (mode) {
        AppThemeMode.system => ThemeMode.system,
        AppThemeMode.dark => ThemeMode.dark,
        AppThemeMode.light => ThemeMode.light,
      },
      routerConfig: ref.watch(appRouterProvider),
    );
  }
}
