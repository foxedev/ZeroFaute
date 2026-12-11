import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'online_checker.dart';
import 'reminders.dart';

/// Réglages de l'application (persistés) et services associés.
class AppSettings extends ChangeNotifier {
  AppSettings({SharedPreferences? prefs, Reminders? reminders, OnlineChecker? checker})
      : _prefs = prefs,
        reminders = reminders ?? const NoopReminders(),
        _checker = checker;

  static const _key = 'settings_v1';
  SharedPreferences? _prefs;

  final Reminders reminders;
  OnlineChecker? _checker;

  /// Correcteur en ligne (créé à la première utilisation).
  OnlineChecker get checker => _checker ??= OnlineChecker();

  /// Analyse en ligne activée (LanguageTool).
  bool onlineCheck = true;

  bool reminderOn = false;
  int reminderHour = 19;
  int reminderMinute = 0;

  Future<void> load() async {
    _prefs ??= await SharedPreferences.getInstance();
    final raw = _prefs!.getString(_key);
    if (raw == null) return;
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      onlineCheck = j['online'] as bool? ?? true;
      reminderOn = j['reminder'] as bool? ?? false;
      reminderHour = j['hour'] as int? ?? 19;
      reminderMinute = j['minute'] as int? ?? 0;
    } catch (_) {
      // Réglages illisibles : valeurs par défaut.
    }
    notifyListeners();
  }

  Future<void> _save() async {
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setString(
      _key,
      jsonEncode({'online': onlineCheck, 'reminder': reminderOn, 'hour': reminderHour, 'minute': reminderMinute}),
    );
  }

  Future<void> setOnlineCheck(bool value) async {
    onlineCheck = value;
    notifyListeners();
    await _save();
  }

  /// Active, désactive ou déplace le rappel. Renvoie false si le rappel n'a pas
  /// pu être programmé (autorisation refusée ou plateforme non prise en charge).
  Future<bool> setReminder(bool on, {int? hour, int? minute}) async {
    reminderHour = hour ?? reminderHour;
    reminderMinute = minute ?? reminderMinute;
    var ok = true;
    if (on) {
      try {
        ok = await reminders.schedule(reminderHour, reminderMinute);
      } catch (_) {
        ok = false;
      }
    } else {
      try {
        await reminders.cancel();
      } catch (_) {
        // Rien à annuler.
      }
    }
    reminderOn = on && ok;
    notifyListeners();
    await _save();
    return ok;
  }

  /// Reprogramme le rappel au démarrage (fuseau horaire ou heure modifiés).
  Future<void> restoreReminder() async {
    if (!reminderOn || !reminders.supported) return;
    try {
      await reminders.schedule(reminderHour, reminderMinute);
    } catch (_) {
      // Le rappel reste enregistré ; il sera reprogrammé au prochain démarrage.
    }
  }
}
