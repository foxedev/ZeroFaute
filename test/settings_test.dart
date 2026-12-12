import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zero_faute/services/reminders.dart';
import 'package:zero_faute/services/settings.dart';

class FakeReminders implements Reminders {
  FakeReminders({this.allow = true});
  bool allow;
  final calls = <String>[];

  @override
  bool get supported => true;

  @override
  Future<bool> schedule(int hour, int minute) async {
    calls.add('schedule $hour:$minute');
    return allow;
  }

  @override
  Future<void> cancel() async => calls.add('cancel');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('par défaut : analyse en ligne activée, pas de rappel', () {
    final s = AppSettings();
    expect(s.onlineCheck, isTrue);
    expect(s.reminderOn, isFalse);
    expect(s.reminders.supported, isFalse);
  });

  test('rappel programmé, déplacé, annulé et enregistré', () async {
    final prefs = await SharedPreferences.getInstance();
    final fake = FakeReminders();
    final s = AppSettings(prefs: prefs, reminders: fake);
    expect(await s.setReminder(true), isTrue);
    expect(await s.setReminder(true, hour: 8, minute: 30), isTrue);
    await s.setOnlineCheck(false);

    final reloaded = AppSettings(prefs: prefs, reminders: fake);
    await reloaded.load();
    expect(reloaded.reminderOn, isTrue);
    expect((reloaded.reminderHour, reloaded.reminderMinute), (8, 30));
    expect(reloaded.onlineCheck, isFalse);
    await reloaded.restoreReminder();

    await reloaded.setReminder(false);
    expect(reloaded.reminderOn, isFalse);
    expect(fake.calls, ['schedule 19:0', 'schedule 8:30', 'schedule 8:30', 'cancel']);
  });

  test('autorisation refusée : le rappel reste désactivé', () async {
    final s = AppSettings(reminders: FakeReminders(allow: false));
    expect(await s.setReminder(true), isFalse);
    expect(s.reminderOn, isFalse);
  });

  test('plateforme sans rappel : rien n\'est programmé', () async {
    final s = AppSettings();
    expect(await s.setReminder(true), isFalse);
    expect(s.reminderOn, isFalse);
  });

  test('taille du texte et lecture facilitée enregistrées', () async {
    final prefs = await SharedPreferences.getInstance();
    final s = AppSettings(prefs: prefs);
    expect(s.textScale, 1.0);
    expect(s.easyReading, isFalse);
    await s.setTextScale(1.3);
    await s.setTextScale(7); // Valeur non proposée : ignorée.
    await s.setEasyReading(true);
    final reloaded = AppSettings(prefs: prefs);
    await reloaded.load();
    expect(reloaded.textScale, 1.3);
    expect(reloaded.easyReading, isTrue);
  });

  test('réglages de la dictée orale enregistrés', () async {
    final prefs = await SharedPreferences.getInstance();
    final s = AppSettings(prefs: prefs);
    expect(s.dictationPace, DictationPace.normal);
    expect(s.dictationPunctuation, isTrue);
    expect(s.dictationRepeat, isTrue);
    await s.setDictation(pace: DictationPace.slow, punctuation: false);
    await s.setDictation(repeat: false);
    final reloaded = AppSettings(prefs: prefs);
    await reloaded.load();
    expect(reloaded.dictationPace, DictationPace.slow);
    expect(reloaded.dictationPunctuation, isFalse);
    expect(reloaded.dictationRepeat, isFalse);
  });
}
