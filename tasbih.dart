import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core.dart';

class TasbihPage extends StatefulWidget {
  const TasbihPage({super.key});
  @override
  State<TasbihPage> createState() => _TasbihPageState();
}

class _TasbihPageState extends State<TasbihPage> {
  int count = 0, target = 33;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) => setState(() {
          count = p.getInt('tasbih') ?? 0;
          target = p.getInt('tasbihTarget') ?? 33;
        }));
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setInt('tasbih', count);
    await p.setInt('tasbihTarget', target);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(t('tasbih'))),
      body: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Wrap(spacing: 8, children: [
            for (final n in [33, 99, 100])
              ChoiceChip(
                label: Text('${t('target')} $n'),
                selected: target == n,
                onSelected: (_) { setState(() => target = n); _save(); },
              ),
          ]),
          const SizedBox(height: 32),
          GestureDetector(
            onTap: () {
              setState(() => count++);
              count % target == 0 ? HapticFeedback.heavyImpact() : HapticFeedback.lightImpact();
              _save();
            },
            child: Container(
              width: 240, height: 240,
              alignment: Alignment.center,
              decoration: BoxDecoration(shape: BoxShape.circle, color: card, border: Border.all(color: gold, width: 3)),
              child: Text('$count', style: const TextStyle(fontSize: 72, color: gold, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 24),
          TextButton(onPressed: () { setState(() => count = 0); _save(); }, child: Text(t('reset'))),
        ]),
      ),
    );
  }
}
