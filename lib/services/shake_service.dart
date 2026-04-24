import 'dart:async';
import 'dart:math';
import 'package:sensors_plus/sensors_plus.dart';

class ShakeService {
  StreamSubscription? _subscription;
  DateTime? _lastShakeTime;
  final Duration _cooldown = const Duration(seconds: 5);

  void startListening({
    required double threshold,
    required Function() onShake,
  }) {
    _subscription?.cancel();
    _subscription = userAccelerometerEvents.listen((UserAccelerometerEvent event) {
      double acceleration = sqrt(event.x * event.x + event.y * event.y + event.z * event.z);

      if (acceleration > threshold) {
        final now = DateTime.now();
        if (_lastShakeTime == null || now.difference(_lastShakeTime!) > _cooldown) {
          _lastShakeTime = now;
          onShake();
        }
      }
    });
  }

  void stopListening() {
    _subscription?.cancel();
  }
}
