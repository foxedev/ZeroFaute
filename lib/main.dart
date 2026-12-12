import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'screens/home_shell.dart';
import 'services/progress.dart';
import 'services/reminders.dart';
import 'services/settings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = ProgressStore();
  final settings = AppSettings(reminders: LocalReminders());
  await Future.wait([store.load(), settings.load()]);
  runApp(ZeroFauteApp(store: store, settings: settings));
  // Sans attendre : le rappel est reprogrammé en arrière-plan.
  settings.restoreReminder();
}

/// Donne accès à la progression depuis n'importe quel écran.
class ProgressScope extends InheritedNotifier<ProgressStore> {
  const ProgressScope({super.key, required ProgressStore store, required super.child}) : super(notifier: store);

  static ProgressStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ProgressScope>();
    assert(scope != null, 'ProgressScope manquant');
    return scope!.notifier!;
  }
}

/// Donne accès aux réglages (analyse en ligne, rappel quotidien).
class SettingsScope extends InheritedNotifier<AppSettings> {
  const SettingsScope({super.key, required AppSettings settings, required super.child}) : super(notifier: settings);

  static AppSettings of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<SettingsScope>();
    assert(scope != null, 'SettingsScope manquant');
    return scope!.notifier!;
  }
}

class ZeroFauteApp extends StatelessWidget {
  ZeroFauteApp({super.key, required this.store, AppSettings? settings}) : settings = settings ?? AppSettings();
  final ProgressStore store;
  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    return SettingsScope(
      settings: settings,
      child: ProgressScope(
        store: store,
        child: ListenableBuilder(
          listenable: settings,
          builder: (context, _) => MaterialApp(
            title: 'Zéro Faute',
            debugShowCheckedModeBanner: false,
            locale: const Locale('fr'),
            supportedLocales: const [Locale('fr')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: appTheme(Brightness.light, easyReading: settings.easyReading),
            darkTheme: appTheme(Brightness.dark, easyReading: settings.easyReading),
            builder: (context, child) => _scaled(context, child!, settings.textScale),
            home: const HomeShell(),
          ),
        ),
      ),
    );
  }
}

/// Applique la taille de texte choisie dans l'application, en plus de celle
/// du téléphone.
Widget _scaled(BuildContext context, Widget child, double factor) {
  if (factor == 1.0) return child;
  final media = MediaQuery.of(context);
  final system = media.textScaler.scale(16) / 16;
  return MediaQuery(
    data: media.copyWith(textScaler: TextScaler.linear(system * factor)),
    child: child,
  );
}

/// Thème de l'application ; [easyReading] espace lettres, mots et lignes
/// (confort de lecture, dyslexie, fatigue visuelle).
ThemeData appTheme(Brightness brightness, {bool easyReading = false}) {
  final base = ThemeData(colorSchemeSeed: const Color(0xFF3F51B5), brightness: brightness, useMaterial3: true);
  if (!easyReading) return base;
  return base.copyWith(textTheme: easyReadingTextTheme(base.textTheme));
}

/// Espacements de la lecture facilitée.
const double easyLetterSpacing = 0.6;
const double easyWordSpacing = 3;
const double easyLineHeight = 1.6;

TextTheme easyReadingTextTheme(TextTheme t) {
  TextStyle? f(TextStyle? s) =>
      s?.copyWith(letterSpacing: easyLetterSpacing, wordSpacing: easyWordSpacing, height: easyLineHeight);
  return t.copyWith(
    displayLarge: f(t.displayLarge),
    displayMedium: f(t.displayMedium),
    displaySmall: f(t.displaySmall),
    headlineLarge: f(t.headlineLarge),
    headlineMedium: f(t.headlineMedium),
    headlineSmall: f(t.headlineSmall),
    titleLarge: f(t.titleLarge),
    titleMedium: f(t.titleMedium),
    titleSmall: f(t.titleSmall),
    bodyLarge: f(t.bodyLarge),
    bodyMedium: f(t.bodyMedium),
    bodySmall: f(t.bodySmall),
    labelLarge: f(t.labelLarge),
    labelMedium: f(t.labelMedium),
    labelSmall: f(t.labelSmall),
  );
}
