import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habits/app/app_effects.dart';
import 'package:habits/app/providers.dart';
import 'package:habits/app/router.dart';
import 'package:habits/app/texts.dart';
import 'package:habits/app/theme.dart';
import 'package:habits/domain/settings.dart';
import 'package:habits/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class HabitsApp extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(currentSettingsProvider);
    final router = ref.watch(routerProvider);
    return DynamicColorBuilder(
      builder: (lightWallpaper, darkWallpaper) {
        final wallpaper = settings.dynamicColor;
        return MaterialApp.router(
          onGenerateTitle: (context) => context.l10n.appTitle,
          debugShowCheckedModeBanner: false,
          theme: appTheme(appColorScheme(.light, wallpaper: wallpaper ? lightWallpaper : null)),
          darkTheme: appTheme(appColorScheme(.dark, wallpaper: wallpaper ? darkWallpaper : null)),
          themeMode: switch (settings.theme) {
            ThemePreference.system => ThemeMode.system,
            ThemePreference.light => ThemeMode.light,
            ThemePreference.dark => ThemeMode.dark,
          },
          // The material_ui delegates bring their own Cupertino and widgets
          // localizations.
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
          builder: (context, child) => AppEffects(child: child!),
        );
      },
    );
  }
}
