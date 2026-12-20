import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import 'azkar.dart';
import 'core.dart';
import 'prayer_service.dart';
import 'qibla.dart';
import 'quran.dart';
import 'setup.dart';
import 'tasbih.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int tab = 0;
  String name = '', country = '', city = '', area = '';
  PrayerData? data;
  bool loading = true, failed = false, adhanOn = true;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    _load();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && data != null) setState(() {});
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    setState(() {
      name = p.getString('name') ?? '';
      country = p.getString('country') ?? '';
      city = p.getString('city') ?? '';
      area = p.getString('area') ?? '';
      adhanOn = p.getBool('adhanOn') ?? true;
      loading = true;
      failed = false;
    });
    try {
      final d = await loadPrayerData(city, country);
      if (!mounted) return;
      setState(() { data = d; loading = false; });
      if (adhanOn) { await scheduleAdhan(d); } else { await cancelAdhan(); }
    } catch (_) {
      if (mounted) setState(() { failed = true; loading = false; });
    }
  }

  // current prayer, next prayer and time left (in the city's own time zone)
  ({String cur, String curTime, String next, Duration left})? _status() {
    final d = data!;
    final loc = d.loc;
    final now = tz.TZDateTime.now(loc);
    final ev = <MapEntry<String, tz.TZDateTime>>[];
    for (final day in d.days) {
      for (final k in mainPrayers) { ev.add(MapEntry(k, day.at(k, loc))); }
    }
    final ni = ev.indexWhere((e) => e.value.isAfter(now));
    if (ni < 0) return null;
    final cur = ni > 0 ? ev[ni - 1] : null;
    return (
      cur: cur?.key ?? 'Isha',
      curTime: cur == null ? '--:--' : fmt12(cur.value.hour, cur.value.minute),
      next: ev[ni].key,
      left: ev[ni].value.difference(now),
    );
  }

  Widget _error() => Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(t('error')),
          const SizedBox(height: 12),
          FilledButton(onPressed: _load, child: Text(t('retry'))),
        ]),
      );

  Widget _tile(IconData ic, String label, Widget page) => Expanded(
        child: InkWell(
          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => page)),
          child: Column(children: [
            CircleAvatar(radius: 28, backgroundColor: card, child: Icon(ic, color: gold, size: 28)),
            const SizedBox(height: 6),
            Text(label, style: const TextStyle(fontSize: 13)),
          ]),
        ),
      );

  Widget _homeTab() {
    if (loading) return const Center(child: CircularProgressIndicator());
    final s = failed || data == null ? null : _status();
    final today = data?.today;
    if (s == null || today == null) return _error();
    final hijri = '${today.hDay} ${lang.value == 'ar' ? today.hMonAr : today.hMonEn} ${today.hYear} AH';
    return ListView(padding: const EdgeInsets.all(16), children: [
      Row(children: [
        const Icon(Icons.location_on, color: gold),
        const SizedBox(width: 6),
        Expanded(child: Text([if (area.isNotEmpty) area, city].join(', '), style: const TextStyle(fontSize: 18))),
      ]),
      const SizedBox(height: 14),
      InkWell(
        onTap: () => setState(() => tab = 1),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(20), border: Border.all(color: gold, width: 1)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(hijri, style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 12),
            Text(t(s.cur), style: const TextStyle(fontSize: 26, color: gold)),
            Text(s.curTime, style: const TextStyle(fontSize: 44, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('${t('nextIn')} ${t(s.next)}: ${fmtDur(s.left)}'),
            const Divider(height: 28),
            Row(children: [
              Expanded(child: Text(t('tapMore'), style: const TextStyle(color: Colors.white70))),
              const Icon(Icons.arrow_forward, color: gold),
            ]),
          ]),
        ),
      ),
      const SizedBox(height: 22),
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _tile(Icons.menu_book, t('quran'), const QuranPage()),
        _tile(Icons.front_hand, t('azkar'), const AzkarPage()),
        _tile(Icons.explore, t('qibla'), QiblaPage(lat: data!.lat, lng: data!.lng)),
        _tile(Icons.radio_button_checked, t('tasbih'), const TasbihPage()),
      ]),
    ]);
  }

  Widget _prayerTab() {
    if (loading) return const Center(child: CircularProgressIndicator());
    final s = failed || data == null ? null : _status();
    final today = data?.today;
    if (s == null || today == null) return _error();
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text('${t('hello')}, $name', style: const TextStyle(fontSize: 20, color: gold)),
      const SizedBox(height: 4),
      Text([if (area.isNotEmpty) area, city, country].join(', ')),
      const SizedBox(height: 16),
      for (final k in prayerKeys)
        Card(
          color: k == s.next ? gold : card,
          child: ListTile(
            title: Text(t(k), style: TextStyle(fontSize: 20, color: k == s.next ? green : null)),
            trailing: Text(fmtHm(today.times[k]!),
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: k == s.next ? green : gold)),
          ),
        ),
    ]);
  }

  Widget _settingsTab() => ListView(padding: const EdgeInsets.all(20), children: [
        Text(t('language'), style: const TextStyle(color: gold, fontSize: 18)),
        const SizedBox(height: 8),
        const LangChips(),
        const SizedBox(height: 16),
        SwitchListTile(
          title: Text(t('adhan')),
          value: adhanOn,
          activeColor: gold,
          onChanged: (v) async {
            (await SharedPreferences.getInstance()).setBool('adhanOn', v);
            setState(() => adhanOn = v);
            if (data != null) { v ? await scheduleAdhan(data!) : await cancelAdhan(); }
          },
        ),
        const SizedBox(height: 16),
        OutlinedButton(
          onPressed: () => Navigator.of(context)
              .push(MaterialPageRoute(builder: (_) => const SetupPage()))
              .then((_) => _load()),
          child: Text(t('change')),
        ),
      ]);

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: lang,
      builder: (_, __, ___) => Scaffold(
        appBar: AppBar(title: Text(t('app'))),
        body: [_homeTab(), _prayerTab(), _settingsTab()][tab],
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (i) => setState(() => tab = i),
          destinations: [
            NavigationDestination(icon: const Icon(Icons.home), label: t('home')),
            NavigationDestination(icon: const Icon(Icons.access_time), label: t('prayer')),
            NavigationDestination(icon: const Icon(Icons.settings), label: t('settings')),
          ],
        ),
      ),
    );
  }
}
