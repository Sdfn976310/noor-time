import 'dart:convert';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'core.dart';

const prayerKeys = ['Fajr', 'Sunrise', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'];
const mainPrayers = ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'];

class Day {
  final int y, m, d;
  final Map<String, String> times;
  final String hDay, hMonEn, hMonAr, hYear;
  Day(this.y, this.m, this.d, this.times, this.hDay, this.hMonEn, this.hMonAr, this.hYear);

  tz.TZDateTime at(String k, tz.Location loc) {
    final p = times[k]!.split(':');
    return tz.TZDateTime(loc, y, m, d, int.parse(p[0]), int.parse(p[1]));
  }
}

class PrayerData {
  final List<Day> days;
  final String zone;
  final double lat, lng;
  PrayerData(this.days, this.zone, this.lat, this.lng);
  tz.Location get loc => tz.getLocation(zone);

  Day? get today {
    final n = tz.TZDateTime.now(loc);
    for (final d in days) {
      if (d.y == n.year && d.m == n.month && d.d == n.day) return d;
    }
    return null;
  }
}

PrayerData _parse(List list) {
  final days = <Day>[];
  for (final e in list) {
    final g = (e['date']['gregorian']['date'] as String).split('-'); // dd-mm-yyyy
    final h = e['date']['hijri'];
    final tm = e['timings'] as Map;
    days.add(Day(
      int.parse(g[2]), int.parse(g[1]), int.parse(g[0]),
      {for (final k in prayerKeys) k: (tm[k] as String).split(' ').first},
      '${h['day']}', '${h['month']['en']}', '${h['month']['ar']}', '${h['year']}',
    ));
  }
  final meta = list.first['meta'];
  return PrayerData(days, meta['timezone'], (meta['latitude'] as num).toDouble(),
      (meta['longitude'] as num).toDouble());
}

/// Loads this month (and next month late in the month). Falls back to the cache offline.
Future<PrayerData> loadPrayerData(String city, String country) async {
  final p = await SharedPreferences.getInstance();
  final now = DateTime.now();
  final m = methodFor(country);
  final all = <dynamic>[];
  try {
    for (var i = 0; i < (now.day > 20 ? 2 : 1); i++) {
      final dt = DateTime(now.year, now.month + i, 1);
      final u = Uri.https('api.aladhan.com', '/v1/calendarByCity/${dt.year}/${dt.month}',
          {'city': city, 'country': country, 'method': '${m[0]}', 'school': '${m[1]}'});
      final r = await http.get(u).timeout(const Duration(seconds: 20));
      all.addAll(jsonDecode(utf8.decode(r.bodyBytes))['data'] as List);
    }
    await p.setString('cache', jsonEncode(all));
    await p.setString('cache_key', '$country|$city');
  } catch (_) {
    if (p.getString('cache_key') != '$country|$city') rethrow;
    all
      ..clear()
      ..addAll(jsonDecode(p.getString('cache')!) as List);
  }
  return _parse(all);
}

final _plugin = FlutterLocalNotificationsPlugin();

Future<void> initNotifications() async {
  tzdata.initializeTimeZones();
  await _plugin.initialize(const InitializationSettings(
    android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    iOS: DarwinInitializationSettings(),
  ));
  final a = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
  await a?.requestNotificationsPermission();
  await a?.requestExactAlarmsPermission();
}

Future<void> cancelAdhan() => _plugin.cancelAll();

/// Schedules the adhan for the next days (max 50 notifications).
Future<void> scheduleAdhan(PrayerData d) async {
  try {
    await _plugin.cancelAll();
    final loc = d.loc;
    final now = tz.TZDateTime.now(loc);
    var id = 0;
    for (final day in d.days) {
      for (final k in mainPrayers) {
        final when = day.at(k, loc);
        if (!when.isAfter(now)) continue;
        if (id >= 50) return;
        final fajr = k == 'Fajr';
        final sound = fajr ? 'adhan_fajr' : 'adhan';
        await _plugin.zonedSchedule(
          id++, t(k), t('timeNow'), when,
          NotificationDetails(
            android: AndroidNotificationDetails(
              '${sound}_v1', fajr ? 'Fajr adhan' : 'Adhan',
              importance: Importance.max,
              priority: Priority.high,
              playSound: true,
              sound: RawResourceAndroidNotificationSound(sound),
              audioAttributesUsage: AudioAttributesUsage.alarm,
            ),
            iOS: const DarwinNotificationDetails(presentSound: true),
          ),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        );
      }
    }
  } catch (_) {}
}
