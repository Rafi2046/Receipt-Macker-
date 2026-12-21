import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../features/settings/domain/models/app_theme_preference.dart';
import '../features/settings/presentation/view_models/app_settings_view_model.dart';
import '../l10n/gen/app_localizations.dart';
import 'monetization_starter.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';
import 'theme/theme_reveal.dart';

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsViewModelProvider);
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      // No colour cross-fade: it rebuilds every widget on every frame and
      // fights the theme reveal. ThemeReveal shows the change instead.
      themeAnimationDuration: Duration.zero,
      themeMode: switch (settings.theme) {
        AppThemePreference.system => ThemeMode.system,
        AppThemePreference.light => ThemeMode.light,
        AppThemePreference.dark => ThemeMode.dark,
      },
      locale: Locale(settings.language.code),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: ref.watch(appRouterProvider),
      builder: (context, child) => ThemeReveal(
        child: MonetizationStarter(child: child ?? const SizedBox.shrink()),
      ),
    );
  }
}
