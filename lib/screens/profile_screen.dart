import 'package:flutter/material.dart';

import '../data/curriculum.dart';
import '../main.dart';
import '../services/practice.dart';
import '../services/progress.dart';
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
