import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'core.dart';

Future<dynamic> _get(String url) async {
  final r = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 20));
  return jsonDecode(utf8.decode(r.bodyBytes))['data'];
}

class QuranPage extends StatefulWidget {
  const QuranPage({super.key});
  @override
  State<QuranPage> createState() => _QuranPageState();
}

class _QuranPageState extends State<QuranPage> {
  List? surahs;
  bool failed = false;

  @override
  void initState() {
    super.initState();
    _get('https://api.alquran.cloud/v1/surah')
        .then((d) => setState(() => surahs = d as List))
        .catchError((_) => setState(() => failed = true));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(t('quran'))),
      body: failed
          ? Center(child: Text(t('error')))
          : surahs == null
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                  itemCount: surahs!.length,
                  itemBuilder: (_, i) {
                    final s = surahs![i];
                    return ListTile(
                      leading: CircleAvatar(backgroundColor: card, child: Text('${s['number']}', style: const TextStyle(color: gold))),
                      title: Text('${s['englishName']}'),
                      subtitle: Text('${s['numberOfAyahs']} ${t('ayahs')}'),
                      trailing: Text('${s['name']}', style: const TextStyle(fontSize: 22, color: gold)),
                      onTap: () => Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) => SurahPage(n: s['number'] as int, title: '${s['englishName']}'))),
                    );
                  },
                ),
    );
  }
}

class SurahPage extends StatefulWidget {
  final int n;
  final String title;
  const SurahPage({super.key, required this.n, required this.title});
  @override
  State<SurahPage> createState() => _SurahPageState();
}

class _SurahPageState extends State<SurahPage> {
  List? ar, tr;
  bool failed = false;

  @override
  void initState() {
    super.initState();
    final l = lang.value;
    final eds = l == 'ar' ? 'quran-uthmani' : 'quran-uthmani,${l == 'en' ? 'en.sahih' : 'bn.bengali'}';
    _get('https://api.alquran.cloud/v1/surah/${widget.n}/editions/$eds').then((d) {
      final list = d as List;
      setState(() {
        ar = list[0]['ayahs'] as List;
        tr = list.length > 1 ? list[1]['ayahs'] as List : null;
      });
    }).catchError((_) => setState(() => failed = true));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: failed
          ? Center(child: Text(t('error')))
          : ar == null
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: ar!.length,
                  itemBuilder: (_, i) => Card(
                    color: card,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        Directionality(
                          textDirection: TextDirection.rtl,
                          child: Text('${ar![i]['text']}', style: const TextStyle(fontSize: 26, height: 2)),
                        ),
                        if (tr != null) ...[
                          const SizedBox(height: 8),
                          Text('${ar![i]['numberInSurah']}. ${tr![i]['text']}',
                              style: const TextStyle(fontSize: 15, color: Colors.white70)),
                        ],
                      ]),
                    ),
                  ),
                ),
    );
  }
}
