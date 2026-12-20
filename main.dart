import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core.dart';
import 'home.dart';
import 'prayer_service.dart';
import 'setup.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await initNotifications();
  } catch (_) {}
  final p = await SharedPreferences.getInstance();
  lang.value = p.getString('lang') ?? 'bn';
  runApp(NoorTimeApp(done: p.getString('city') != null));
}

class NoorTimeApp extends StatelessWidget {
  final bool done;
  const NoorTimeApp({super.key, required this.done});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: lang,
      builder: (_, l, __) => MaterialApp(
        title: 'Noor Time',
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark(useMaterial3: true).copyWith(
          scaffoldBackgroundColor: green,
          colorScheme: const ColorScheme.dark(primary: gold, surface: card),
          appBarTheme: const AppBarTheme(backgroundColor: green, foregroundColor: gold),
        ),
        builder: (ctx, child) => Directionality(
          textDirection: l == 'ar' ? TextDirection.rtl : TextDirection.ltr,
          child: child!,
        ),
        home: done ? const HomePage() : const SetupPage(),
      ),
    );
  }
}
