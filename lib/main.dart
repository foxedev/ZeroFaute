import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'screens/home_shell.dart';
import 'services/progress.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = ProgressStore();
  await store.load();
  runApp(ZeroFauteApp(store: store));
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

class ZeroFauteApp extends StatelessWidget {
  const ZeroFauteApp({super.key, required this.store});
  final ProgressStore store;

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF3F51B5);
    return ProgressScope(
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
    );
  }
}
