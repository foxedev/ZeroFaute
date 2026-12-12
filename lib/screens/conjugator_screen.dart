import 'package:flutter/material.dart';

import '../services/conjugator.dart';

class ConjugatorScreen extends StatefulWidget {
  const ConjugatorScreen({super.key});

  @override
  State<ConjugatorScreen> createState() => _ConjugatorScreenState();
}

class _ConjugatorScreenState extends State<ConjugatorScreen> {
  final _controller = TextEditingController(text: 'être');
  ConjugationTable? _table;
  String? _error;

  @override
  void initState() {
    super.initState();
    _search();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _search() {
    final t = conjugate(_controller.text);
    setState(() {
      _table = t;
      _error = t == null
          ? 'Verbe non reconnu ou trop particulier. Écrivez un verbe à l\'infinitif (« prendre », « se lever », « s\'asseoir »). '
              'Sont pris en charge : les verbes en -er et en -ir (finir), ${irregularVerbs.length} verbes irréguliers et leurs familles '
              '(comprendre, devenir, découvrir…), les verbes comme vendre, craindre, conduire et connaître.'
          : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final table = _table;
    return Scaffold(
      appBar: AppBar(title: const Text('Conjugueur')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _controller,
            autocorrect: false,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              labelText: 'Verbe à l\'infinitif',
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(icon: const Icon(Icons.search), onPressed: _search),
            ),
            onSubmitted: (_) => _search(),
          ),
          const SizedBox(height: 12),
          if (_error != null) Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          if (table != null) ...[
            Text(table.verb, style: Theme.of(context).textTheme.headlineMedium),
            if (table.warning != null)
              Padding(padding: const EdgeInsets.only(top: 6), child: Text('ℹ️ ${table.warning}')),
            const SizedBox(height: 8),
            for (final e in table.tenses.entries)
              Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(e.key, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    for (final f in e.value) Text(f, style: const TextStyle(fontSize: 17, height: 1.5)),
                  ]),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
