import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:vibration/vibration.dart';
import 'package:shake2calm/services/tts_service.dart';

enum BreathingPattern {
  p478(4, 7, 8, "4-7-8"),
  box(4, 4, 4, "Kutu"),
  relax(4, 2, 4, "Rahatlatıcı");

  final int inhale;
  final int hold;
  final int exhale;
  final String label;

  const BreathingPattern(this.inhale, this.hold, this.exhale, this.label);

  static BreathingPattern fromString(String val) {
    return BreathingPattern.values.firstWhere(
      (e) => e.name == val || e.label == val,
      orElse: () => BreathingPattern.p478,
    );
  }
}

class BreathingScreen extends StatefulWidget {
  final BreathingPattern pattern;

  const BreathingScreen({super.key, this.pattern = BreathingPattern.p478});

  @override
  State<BreathingScreen> createState() => _BreathingScreenState();
}

class _BreathingScreenState extends State<BreathingScreen> with TickerProviderStateMixin {
  bool _isActive = true;
  String _status = "Nefes Al";
  int _countdown = 0;
  late AnimationController _controller;
  final TTSService _ttsService = TTSService();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: widget.pattern.inhale),
    );
    _initTTSAndStart();
  }

  Future<void> _initTTSAndStart() async {
    await _ttsService.init();
    _startCycle();
  }

  @override
  void dispose() {
    _isActive = false;
    _ttsService.stop();
    _controller.dispose();
    super.dispose();
  }

  void _startCycle() async {
    while (_isActive) {
      // Nefes Al
      if (!_isActive) break;
      _update("Nefes Al", widget.pattern.inhale);
      _ttsService.speak("Derin bir nefes al");
      _controller.duration = Duration(seconds: widget.pattern.inhale);
      _controller.forward();
      _vibrate(500);
      await _wait(widget.pattern.inhale);

      // Tut
      if (!_isActive) break;
      _update("Tut", widget.pattern.hold);
      _ttsService.speak("Şimdi nefesini tut");
      _vibrate(300);
      await _wait(widget.pattern.hold);

      // Ver
      if (!_isActive) break;
      _update("Nefes Ver", widget.pattern.exhale);
      _ttsService.speak("Yavaşça ağzından nefes ver");
      _controller.duration = Duration(seconds: widget.pattern.exhale);
      _controller.reverse(from: 1.0);
      _vibrate(500);
      await _wait(widget.pattern.exhale);
    }
  }

  void _update(String status, int seconds) {
    if (mounted) {
      setState(() {
        _status = status;
        _countdown = seconds;
      });
    }
  }

  Future<void> _wait(int seconds) async {
    for (int i = seconds; i > 0; i--) {
      if (!_isActive) return;
      if (mounted) setState(() => _countdown = i);
      await Future.delayed(const Duration(seconds: 1));
    }
  }

  void _vibrate(int duration) async {
    if (await Vibration.hasVibrator() ?? false) {
      Vibration.vibrate(duration: duration);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0A191A),
      ),
      child: Scaffold(
        body: Stack(
          children: [
            Positioned.fill(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: RadialGradient(
                    colors: [Color(0xFF1B4D4F), Color(0xFF0A191A)],
                    radius: 1.2,
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 24),
                        child: Text(
                          "Mod: ${widget.pattern.label}",
                          style: const TextStyle(color: Colors.white60),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 32),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Center(
                    child: Column(
                      children: [
                        AnimatedBuilder(
                          animation: _controller,
                          builder: (context, child) {
                            return Container(
                              width: 250,
                              height: 250,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.teal.withOpacity(0.1 + (_controller.value * 0.3)),
                                border: Border.all(
                                  color: Colors.teal.withOpacity(0.5),
                                  width: 2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.teal.withOpacity(0.2 * _controller.value),
                                    blurRadius: 40,
                                    spreadRadius: 20 * _controller.value,
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Text(
                                  "$_countdown",
                                  style: const TextStyle(
                                    fontSize: 64,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 48),
                        Text(
                          _status,
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                            letterSpacing: 1.2,
                          ),
                        ).animate(key: ValueKey(_status)).fadeIn().scale(),
                      ],
                    ),
                  ),
                  const Spacer(),
                  const Padding(
                    padding: EdgeInsets.all(32.0),
                    child: Text(
                      "Gözlerini kapat ve sadece nefesine odaklan.",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
