import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import 'config/l10n/app_localizations.dart';
import 'config/router/router.dart';
import 'config/theme/app_motion.dart';
import 'config/theme/app_theme.dart';
import 'core/demo/demo_mode.dart';
import 'core/di/injection.dart';
import 'core/services/locale_service.dart';
import 'features/authentication/presentation/cubit/auth_cubit.dart';

/// Whether the app follows the device light/dark setting.
///
/// Both themes are built and every screen now reads colour from the theme
/// (`context.colors` / `context.semantics`) rather than the fixed light
/// constants, so the app follows the system setting.
const bool _followSystemTheme = true;

class CoastMfiApp extends StatefulWidget {
  const CoastMfiApp({super.key});

  @override
  State<CoastMfiApp> createState() => _CoastMfiAppState();
}

class _CoastMfiAppState extends State<CoastMfiApp> {
  late final AuthCubit _authCubit;
  late final GoRouter _router;
  late final LocaleService _locale;

  @override
  void initState() {
    super.initState();
    _locale = getIt<LocaleService>();
    _authCubit = getIt<AuthCubit>();
    _router = buildRouter(_authCubit);
    // Resolves the stored session; the router holds on splash until it does.
    _authCubit.restore();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _authCubit,
      // Rebuilds the whole app when the language changes, so the switch on the
      // login screen takes effect immediately rather than on next launch.
      child: ListenableBuilder(
        listenable: _locale,
        builder: (context, _) {
          final locale = _locale.locale;

          return MaterialApp.router(
            title: 'COAST Foundation',
            debugShowCheckedModeBanner: false,
            routerConfig: _router,
            locale: locale,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            theme: buildAppTheme(isBangla: _locale.isBangla),
            darkTheme: buildAppTheme(
              isBangla: _locale.isBangla,
              brightness: Brightness.dark,
            ),
            themeMode: _followSystemTheme ? ThemeMode.system : ThemeMode.light,
            themeAnimationDuration: AppMotion.base,
            themeAnimationCurve: AppMotion.standard,
            // A corner ribbon on every screen in demo mode, so nobody mistakes
            // the bundled data for a real branch.
            builder: demoMode
                ? (context, child) => Banner(
                    message: AppLocalizations.of(context).demoBanner,
                    location: BannerLocation.topEnd,
                    child: child!,
                  )
                : null,
          );
        },
      ),
    );
  }
}
