import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'src/l10n/strings.dart';
import 'src/presenter/home/pages/home_page.dart';
import 'src/presenter/video_compression/controllers/video_compression_controller.dart';
import 'src/shared/services/settings_service.dart';
import 'src/util/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = SettingsService();
  await settings.load();
  final compression = VideoCompressionController(settings);
  runApp(MyApp(settings: settings, compression: compression));
}

class MyApp extends StatelessWidget {
  final SettingsService settings;
  final VideoCompressionController compression;
  const MyApp({
    super.key,
    required this.settings,
    required this.compression,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: settings,
      builder: (context, _) {
        S.setLocale(settings.language);
        return MaterialApp(
          title: S.appName,
          debugShowCheckedModeBanner: false,
          locale: Locale(settings.language),
          supportedLocales: const [Locale('fa'), Locale('en')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: buildTheme(Brightness.light),
          darkTheme: buildTheme(Brightness.dark),
          themeMode: settings.themeMode,
          home: HomePage(settings: settings, compression: compression),
        );
      },
    );
  }
}
