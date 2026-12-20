import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'core.dart';

double qiblaBearing(double lat, double lng) {
  const kLat = 21.4225, kLng = 39.8262; // Kaaba
  final p1 = lat * pi / 180, p2 = kLat * pi / 180, dl = (kLng - lng) * pi / 180;
  final y = sin(dl) * cos(p2);
  final x = cos(p1) * sin(p2) - sin(p1) * cos(p2) * cos(dl);
  return (atan2(y, x) * 180 / pi + 360) % 360;
}

class QiblaPage extends StatelessWidget {
  final double lat, lng;
  const QiblaPage({super.key, required this.lat, required this.lng});

  @override
  Widget build(BuildContext context) {
    final b = qiblaBearing(lat, lng);
    return Scaffold(
      appBar: AppBar(title: Text(t('qibla'))),
      body: StreamBuilder<CompassEvent>(
        stream: FlutterCompass.events,
        builder: (_, s) {
          final h = s.data?.heading;
          if (h == null) {
            return Center(child: Text('${t('compassNA')} ${b.round()}°', textAlign: TextAlign.center));
          }
          return Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Transform.rotate(angle: (b - h) * pi / 180, child: const Icon(Icons.navigation, size: 180, color: gold)),
              const SizedBox(height: 16),
              Text('${b.round()}°', style: const TextStyle(fontSize: 28)),
            ]),
          );
        },
      ),
    );
  }
}
