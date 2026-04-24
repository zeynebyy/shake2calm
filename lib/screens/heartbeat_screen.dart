import 'package:flutter/material.dart';
import 'package:vibration/vibration.dart';
import 'package:shake2calm/services/tts_service.dart';

class HeartbeatScreen extends StatefulWidget {
  const HeartbeatScreen({super.key});

  @override
  State<HeartbeatScreen> createState() => _HeartbeatScreenState();
}

class _HeartbeatScreenState extends State<HeartbeatScreen> {
  bool _isActive = true;
  double _bpm = 120.0; // Start even faster for demonstration
  final double _targetBpm = 60.0;
  final TTSService _ttsService = TTSService();
  bool _hasWarned = false;

  @override
  void initState() {
    super.initState();
    _initTTS();
  }

  Future<void> _initTTS() async {
    await _ttsService.init();
    _startHeartbeat();
  }

  @override
  void dispose() {
    _isActive = false;
    _ttsService.stop();
    super.dispose();
  }

  void _startHeartbeat() async {
    while (_isActive) {
      if (!_isActive) break;

      // Heartbeat pattern: thum-thum
      if (await Vibration.hasVibrator() ?? false) {
        Vibration.vibrate(duration: 100, amplitude: 128);
        await Future.delayed(const Duration(milliseconds: 200));
        Vibration.vibrate(duration: 150, amplitude: 255);
      }

      // Wait based on current BPM
      int delayMs = (60000 / _bpm).round();
      await Future.delayed(Duration(milliseconds: delayMs));

      // Slowly decrease BPM
      if (_bpm > _targetBpm) {
        setState(() {
          _bpm -= 0.8;
        });

        // Warning logic
        if (_bpm > 100 && !_hasWarned) {
          _hasWarned = true;
          _ttsService.speak("Kalp atışınız biraz hızlı görünüyor. Lütfen benimle birlikte derin nefes alarak yavaşlatmaya odaklanın.");
        } else if (_bpm <= 70 && _hasWarned) {
          _hasWarned = false; // Reset for future or just stop warning
          _ttsService.speak("Harika, kalp ritminiz normale dönüyor. Sakinleşiyorsunuz.");
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(
        title: const Text("Kalp Ritmi Simülasyonu"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.8, end: 1.2),
              duration: Duration(milliseconds: (60000 / _bpm / 2).round()),
              curve: Curves.easeInOut,
              builder: (context, value, child) {
                return Transform.scale(
                  scale: value,
                  child: Icon(
                    Icons.favorite,
                    color: Colors.red.withOpacity(0.8),
                    size: 150,
                  ),
                );
              },
              onEnd: () {
                // This doesn't work perfectly for continuous rhythmic loop, 
                // but combined with the manual vibration loop it's okay for MVP.
              },
            ),
            const SizedBox(height: 48),
            Text(
              "Ritme Odaklan",
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Colors.white),
            ),
            const SizedBox(height: 16),
            Text(
              "Hız: ${_bpm.toInt()} BPM",
              style: const TextStyle(color: Colors.white60, fontSize: 18),
            ),
            const SizedBox(height: 48),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                "Titreşim kalp atışınızı taklit eder ve yavaşlar. Kalbinizi bu ritme uydurmaya çalışın.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white38),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
