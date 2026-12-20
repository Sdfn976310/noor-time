import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'core.dart';

class AzkarPage extends StatefulWidget {
  const AzkarPage({super.key});
  @override
  State<AzkarPage> createState() => _AzkarPageState();
}

class _AzkarPageState extends State<AzkarPage> {
  List items = [];
  String q = '';

  @override
  void initState() {
    super.initState();
    rootBundle.loadString('assets/hisn.json').then((s) => setState(() => items = jsonDecode(s) as List));
  }

  @override
  Widget build(BuildContext context) {
    final shown = items.where((e) => (e['t'] as String).contains(q)).toList();
    return Scaffold(
      appBar: AppBar(title: Text(t('azkar'))),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            onChanged: (v) => setState(() => q = v),
            decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: t('search'), border: const OutlineInputBorder()),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: shown.length,
            itemBuilder: (_, i) => ListTile(
              title: Directionality(textDirection: TextDirection.rtl, child: Text('${shown[i]['t']}', style: const TextStyle(fontSize: 19, color: gold))),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => AzkarDetail(title: '${shown[i]['t']}', texts: List<String>.from(shown[i]['x'])))),
            ),
          ),
        ),
      ]),
    );
  }
}

class AzkarDetail extends StatelessWidget {
  final String title;
  final List<String> texts;
  const AzkarDetail({super.key, required this.title, required this.texts});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title, style: const TextStyle(fontSize: 18))),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: ListView(padding: const EdgeInsets.all(12), children: [
          for (final x in texts)
            Card(
              color: card,
              child: Padding(padding: const EdgeInsets.all(16), child: Text(x.trim(), style: const TextStyle(fontSize: 22, height: 1.9))),
            ),
        ]),
      ),
    );
  }
}
