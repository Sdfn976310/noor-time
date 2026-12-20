import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'core.dart';
import 'home.dart';

class LangChips extends StatelessWidget {
  const LangChips({super.key});
  @override
  Widget build(BuildContext context) => Wrap(spacing: 8, children: [
        for (final e in {'bn': 'বাংলা', 'en': 'English', 'ar': 'العربية'}.entries)
          ChoiceChip(
            label: Text(e.value),
            selected: lang.value == e.key,
            onSelected: (_) async {
              lang.value = e.key;
              (await SharedPreferences.getInstance()).setString('lang', e.key);
            },
          ),
      ]);
}

class SetupPage extends StatefulWidget {
  const SetupPage({super.key});
  @override
  State<SetupPage> createState() => _SetupPageState();
}

class _SetupPageState extends State<SetupPage> {
  List<String> countries = [], cities = [];
  String country = '', city = '';
  final areaC = TextEditingController(), nameC = TextEditingController();
  bool busy = false;

  @override
  void initState() {
    super.initState();
    _loadCountries();
  }

  Future<void> _loadCountries() async {
    try {
      final r = await http.get(Uri.parse('https://countriesnow.space/api/v0.1/countries/iso'));
      final d = jsonDecode(r.body)['data'] as List;
      setState(() => countries = [for (final c in d) c['name'] as String]..sort());
    } catch (_) {}
  }

  Future<void> _loadCities(String c) async {
    setState(() { busy = true; cities = []; });
    try {
      final r = await http.post(
        Uri.parse('https://countriesnow.space/api/v0.1/countries/cities'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'country': c}),
      );
      final d = jsonDecode(r.body)['data'] as List;
      cities = [for (final x in d) x as String]..sort();
    } catch (_) {}
    setState(() => busy = false);
  }

  Widget _auto(String label, List<String> opts, void Function(String) onPick, Key key) {
    return Autocomplete<String>(
      key: key,
      optionsBuilder: (v) => v.text.isEmpty
          ? const Iterable<String>.empty()
          : opts.where((o) => o.toLowerCase().contains(v.text.toLowerCase())).take(30),
      onSelected: onPick,
      fieldViewBuilder: (ctx, c, f, _) => TextField(
        controller: c, focusNode: f, onChanged: onPick,
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
      ),
    );
  }

  Future<void> _save() async {
    if (country.trim().isEmpty || city.trim().isEmpty || nameC.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t('needed'))));
      return;
    }
    final p = await SharedPreferences.getInstance();
    await p.setString('country', country.trim());
    await p.setString('city', city.trim());
    await p.setString('area', areaC.text.trim());
    await p.setString('name', nameC.text.trim());
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const HomePage()), (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: lang,
      builder: (_, __, ___) => Scaffold(
        appBar: AppBar(title: Text(t('app'))),
        body: ListView(padding: const EdgeInsets.all(20), children: [
          const LangChips(),
          const SizedBox(height: 20),
          Text(t('pick'), style: const TextStyle(fontSize: 22, color: gold)),
          const SizedBox(height: 16),
          _auto(t('country'), countries, (v) {
            if (v != country) { country = v; city = ''; _loadCities(v); }
          }, const ValueKey('country')),
          const SizedBox(height: 14),
          _auto(t('city'), cities, (v) => city = v, ValueKey('city-$country-${cities.length}')),
          if (busy) const Padding(padding: EdgeInsets.only(top: 8), child: LinearProgressIndicator()),
          const SizedBox(height: 14),
          TextField(controller: areaC, decoration: InputDecoration(labelText: t('area'), border: const OutlineInputBorder())),
          const SizedBox(height: 14),
          TextField(controller: nameC, decoration: InputDecoration(labelText: t('name'), border: const OutlineInputBorder())),
          const SizedBox(height: 24),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: gold, foregroundColor: green, padding: const EdgeInsets.all(16)),
            onPressed: _save,
            child: Text(t('start'), style: const TextStyle(fontSize: 18)),
          ),
        ]),
      ),
    );
  }
}
