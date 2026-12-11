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
    const seed = Color(0xFF3F51B5);
    return SettingsScope(
      settings: settings,
      child: ProgressScope(
        store: store,
        child: MaterialApp(
          title: 'Zéro Faute',
          debugShowCheckedModeBanner: false,
          locale: const Locale('fr'),
          supportedLocales: const [Locale('fr')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: ThemeData(colorSchemeSeed: seed, useMaterial3: true),
          darkTheme: ThemeData(colorSchemeSeed: seed, brightness: Brightness.dark, useMaterial3: true),
          home: const HomeShell(),
        ),
      ),
    );
  }
}
