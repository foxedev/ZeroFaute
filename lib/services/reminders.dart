// Rappel quotidien : une notification locale chaque jour à l'heure choisie.

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

abstract class Reminders {
  /// false si la plateforme ne permet pas de programmer un rappel.
  bool get supported;

  /// Programme le rappel quotidien. Renvoie false si l'autorisation est refusée.
  Future<bool> schedule(int hour, int minute);

  Future<void> cancel();
}

/// Aucun rappel (tests, web, ordinateur).
class NoopReminders implements Reminders {
  const NoopReminders();

  @override
  bool get supported => false;

  @override
  Future<bool> schedule(int hour, int minute) async => false;

  @override
  Future<void> cancel() async {}
}

/// Rappels par notification locale (Android et iOS).
class LocalReminders implements Reminders {
  LocalReminders();

  static const int _id = 1;
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  @override
  bool get supported =>
      !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  Future<void> _init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {
      // Fuseau inconnu : on garde UTC plutôt que de bloquer le rappel.
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
    _ready = true;
  }

  Future<bool> _askPermission() async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      return await android?.requestNotificationsPermission() ?? true;
    }
    final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    return await ios?.requestPermissions(alert: true, sound: true) ?? false;
  }

  @override
  Future<bool> schedule(int hour, int minute) async {
    if (!supported) return false;
    await _init();
    if (!await _askPermission()) return false;
    await _plugin.cancel(id: _id);
    final now = tz.TZDateTime.now(tz.local);
    var at = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (!at.isAfter(now)) {
      at = tz.TZDateTime(tz.local, now.year, now.month, now.day + 1, hour, minute);
    }
    await _plugin.zonedSchedule(
      id: _id,
      scheduledDate: at,
      title: 'Zéro Faute',
      body: '10 minutes aujourd\'hui ? Votre défi du jour et vos révisions vous attendent.',
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'rappel_quotidien',
          'Rappel quotidien',
          channelDescription: 'Rappel pour l\'entraînement du jour',
        ),
        iOS: DarwinNotificationDetails(),
      ),
      // Heure approximative : pas besoin de l'autorisation « alarmes exactes ».
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
    return true;
  }

  @override
  Future<void> cancel() async {
    if (!supported) return;
    await _init();
    await _plugin.cancel(id: _id);
  }
}
