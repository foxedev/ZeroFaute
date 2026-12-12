import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/curriculum.dart';
import '../main.dart';
import '../services/practice.dart';
import '../services/progress.dart';
import '../services/settings.dart';
import '../services/traps.dart';
import 'traps_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = ProgressScope.of(context);
    final next = nextLevel(store.xp);
    final level = store.level;
    final span = next == null ? 1 : next.minXp - level.minXp;
    final progress = next == null ? 1.0 : (store.xp - level.minXp) / span;
    final accuracy = store.answered == 0 ? 0 : (store.correct * 100 / store.answered).round();
    final t = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Mon profil', style: t.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(level.title, style: t.headlineSmall),
              const SizedBox(height: 4),
              Text(next == null ? '${store.xp} XP · niveau maximum atteint 🎉' : '${store.xp} XP · prochain niveau : ${next.title} (${next.minXp} XP)'),
              const SizedBox(height: 10),
              LinearProgressIndicator(value: progress.clamp(0.0, 1.0), minHeight: 10, borderRadius: BorderRadius.circular(8)),
            ]),
          ),
        ),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(child: _Stat(icon: Icons.local_fire_department, value: '${store.streak}', label: 'jours de suite')),
          Expanded(child: _Stat(icon: Icons.track_changes, value: '$accuracy %', label: 'réussite')),
          Expanded(child: _Stat(icon: Icons.quiz, value: '${store.answered}', label: 'exercices')),
        ]),
        if (store.examBest != null)
          Card(
            child: ListTile(
              leading: const Icon(Icons.workspace_premium),
              title: Text('Meilleur examen blanc : ${store.examBest} / 1000'),
              subtitle: Text('Niveau indicatif : ${examLevel(store.examBest!)}'),
            ),
          ),
        Builder(builder: (context) {
          final traps = myTraps(store, max: 3);
          return Card(
            child: ListTile(
              leading: const Icon(Icons.track_changes),
              title: const Text('Mes pièges'),
              subtitle: Text(traps.isEmpty
                  ? 'Aucun piège identifié pour l\'instant.'
                  : traps.map((t) => t.lesson.title).join(' · ')),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const TrapsScreen())),
            ),
          );
        }),
        const SizedBox(height: 16),
        Text('Réglages', style: t.titleLarge),
        const _SettingsCard(),
        const SizedBox(height: 16),
        Text('Confort de lecture', style: t.titleLarge),
        const _ReadingCard(),
        const SizedBox(height: 16),
        Text('Sauvegarde', style: t.titleLarge),
        const _BackupCard(),
        const SizedBox(height: 16),
        Text('Par module', style: t.titleLarge),
        const SizedBox(height: 8),
        for (final m in curriculum)
          Builder(builder: (context) {
            final done = m.lessons.where((l) => store.lessonBest.containsKey(l.id)).length;
            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Text(m.emoji, style: const TextStyle(fontSize: 24)),
              title: Text(m.title),
              subtitle: LinearProgressIndicator(value: done / m.lessons.length),
              trailing: Text('$done/${m.lessons.length}'),
            );
          }),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          icon: const Icon(Icons.delete_outline),
          label: const Text('Réinitialiser ma progression'),
          onPressed: () async {
            final ok = await showDialog<bool>(
              context: context,
              builder: (_) => AlertDialog(
                title: const Text('Tout effacer ?'),
                content: const Text('Votre XP, votre série et votre carnet d\'erreurs seront supprimés. Cette action est définitive.'),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
                  FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Effacer')),
                ],
              ),
            );
            if (ok == true) await store.reset();
          },
        ),
      ],
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard();

  @override
  Widget build(BuildContext context) {
    final settings = SettingsScope.of(context);
    final supported = settings.reminders.supported;
    final time = TimeOfDay(hour: settings.reminderHour, minute: settings.reminderMinute);

    Future<void> setReminder(bool on, {TimeOfDay? at}) async {
      final ok = await settings.setReminder(on, hour: at?.hour, minute: at?.minute);
      if (!ok && on && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Rappel impossible : autorisez les notifications de Zéro Faute dans les réglages du téléphone.'),
        ));
      }
    }

    return Card(
      child: Column(children: [
        SwitchListTile(
          secondary: const Icon(Icons.notifications_active_outlined),
          title: const Text('Rappel quotidien'),
          subtitle: Text(supported
              ? '10 minutes par jour, régulièrement : c\'est ce qui fait progresser le plus vite.'
              : 'Disponible dans l\'application Android et iOS.'),
          value: settings.reminderOn,
          onChanged: supported ? (v) => setReminder(v) : null,
        ),
        if (supported && settings.reminderOn)
          ListTile(
            leading: const Icon(Icons.schedule),
            title: const Text('Heure du rappel'),
            trailing: Text(time.format(context)),
            onTap: () async {
              final picked = await showTimePicker(context: context, initialTime: time);
              if (picked != null) await setReminder(true, at: picked);
            },
          ),
        SwitchListTile(
          secondary: const Icon(Icons.cloud_outlined),
          title: const Text('Analyse en ligne des textes'),
          subtitle: const Text('LanguageTool vérifie grammaire, accords et conjugaison. Vos textes sont envoyés à ses serveurs.'),
          value: settings.onlineCheck,
          onChanged: settings.setOnlineCheck,
        ),
      ]),
    );
  }
}

class _ReadingCard extends StatelessWidget {
  const _ReadingCard();

  static String _label(double scale) => '${(scale * 100).round()} %';

  @override
  Widget build(BuildContext context) {
    final settings = SettingsScope.of(context);
    return Card(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const ListTile(
          leading: Icon(Icons.format_size),
          title: Text('Taille du texte'),
          subtitle: Text('S\'ajoute au réglage du téléphone.'),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<double>(
              showSelectedIcon: false,
              segments: [
                for (final s in AppSettings.textScales) ButtonSegment(value: s, label: Text(_label(s))),
              ],
              selected: {settings.textScale},
              onSelectionChanged: (v) => settings.setTextScale(v.first),
            ),
          ),
        ),
        SwitchListTile(
          secondary: const Icon(Icons.chrome_reader_mode_outlined),
          title: const Text('Lecture facilitée'),
          subtitle: const Text('Lettres, mots et lignes plus espacés : utile en cas de dyslexie ou de fatigue visuelle.'),
          value: settings.easyReading,
          onChanged: settings.setEasyReading,
        ),
      ]),
    );
  }
}

/// Sauvegarde et restauration de la progression par un code à copier-coller.
class _BackupCard extends StatelessWidget {
  const _BackupCard();

  Future<void> _export(BuildContext context) async {
    final code = ProgressScope.of(context).exportCode();
    await Clipboard.setData(ClipboardData(text: code));
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Code copié'),
        content: SingleChildScrollView(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            const Text('Collez ce code dans vos notes ou envoyez-le-vous par e-mail. '
                'Pour retrouver votre progression sur un autre téléphone, choisissez « Restaurer une sauvegarde » et collez-le.'),
            const SizedBox(height: 12),
            SelectableText(code, maxLines: 6, style: const TextStyle(fontFamily: 'monospace', fontSize: 12)),
          ]),
        ),
        actions: [FilledButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
      ),
    );
  }

  Future<void> _import(BuildContext context) async {
    final store = ProgressScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final code = await showDialog<String>(context: context, builder: (_) => const _RestoreDialog());
    if (code == null || code.trim().isEmpty) return;
    final ok = await store.importCode(code);
    messenger.showSnackBar(SnackBar(
      content: Text(ok
          ? 'Progression restaurée : ${store.xp} XP, ${store.lessonsDone} leçons terminées.'
          : 'Code invalide : vérifiez qu\'il a été copié en entier (il commence par ZF1-).'),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(children: [
        ListTile(
          leading: const Icon(Icons.upload_outlined),
          title: const Text('Copier mon code de sauvegarde'),
          subtitle: const Text('Pour changer de téléphone ou réinstaller sans rien perdre.'),
          onTap: () => _export(context),
        ),
        ListTile(
          leading: const Icon(Icons.download_outlined),
          title: const Text('Restaurer une sauvegarde'),
          onTap: () => _import(context),
        ),
      ]),
    );
  }
}

class _RestoreDialog extends StatefulWidget {
  const _RestoreDialog();

  @override
  State<_RestoreDialog> createState() => _RestoreDialogState();
}

class _RestoreDialogState extends State<_RestoreDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Restaurer une sauvegarde'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('Collez votre code de sauvegarde. Il remplacera la progression actuelle de ce téléphone.'),
        const SizedBox(height: 12),
        TextField(
          controller: _controller,
          minLines: 2,
          maxLines: 4,
          autocorrect: false,
          enableSuggestions: false,
          decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'ZF1-…'),
        ),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
        FilledButton(onPressed: () => Navigator.pop(context, _controller.text), child: const Text('Restaurer')),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.value, required this.label});
  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(children: [
          Icon(icon),
          Text(value, style: Theme.of(context).textTheme.titleLarge),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ]),
      ),
    );
  }
}
