import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shake2calm/services/tts_service.dart';

class GroundingScreen extends StatefulWidget {
  const GroundingScreen({super.key});

  @override
  State<GroundingScreen> createState() => _GroundingScreenState();
}

class _GroundingScreenState extends State<GroundingScreen> {
  int _currentStep = 0;
  final TTSService _ttsService = TTSService();

  final List<GroundingStep> _steps = [
    GroundingStep(
      count: 5,
      instruction: "Gördüğün 5 şeyi belirle",
      subtitle: "Çevrene bak ve odaklan.",
      icon: Icons.visibility,
    ),
    GroundingStep(
      count: 4,
      instruction: "Dokunabildiğin 4 şeyi belirle",
      subtitle: "Dokularını hisset (kumaş, masa, vb.)",
      icon: Icons.touch_app,
    ),
    GroundingStep(
      count: 3,
      instruction: "Duyduğun 3 şeyi belirle",
      subtitle: "Uzaklardaki veya yakındaki sesleri dinle.",
      icon: Icons.hearing,
    ),
    GroundingStep(
      count: 2,
      instruction: "Kokladığın 2 şeyi belirle",
      subtitle: "Havadaki kokuları fark etmeye çalış.",
      icon: Icons.air,
    ),
    GroundingStep(
      count: 1,
      instruction: "Tadabildiğin 1 şeyi belirle",
      subtitle: "Ağzındaki tadı veya en son yediğin şeyi düşün.",
      icon: Icons.restaurant,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _initTTS();
  }

  Future<void> _initTTS() async {
    await _ttsService.init();
    _speakStep();
  }

  void _speakStep() {
    _ttsService.speak(_steps[_currentStep].instruction);
  }

  @override
  void dispose() {
    _ttsService.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final step = _steps[_currentStep];

    return Scaffold(
      appBar: AppBar(title: const Text("Topraklama (5-4-3-2-1)")),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              LinearProgressIndicator(
                value: (_currentStep + 1) / _steps.length,
                backgroundColor: Colors.teal.shade50,
                color: Colors.teal,
                minHeight: 8,
              ),
              const Spacer(),
              Icon(step.icon, size: 80, color: Colors.teal).animate(key: ValueKey("icon_anim_$_currentStep")).scale().fadeIn(),
              const SizedBox(height: 32),
              Text(
                "${step.count}",
                style: const TextStyle(fontSize: 80, fontWeight: FontWeight.bold, color: Colors.teal),
              ).animate(key: ValueKey("count_anim_$_currentStep")).slideY(begin: 0.2).fadeIn(),
              Text(
                step.instruction,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Text(
                step.subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18, color: Colors.blueGrey),
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: () {
                  if (_currentStep < _steps.length - 1) {
                    setState(() => _currentStep++);
                    _speakStep();
                  } else {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Harika iş çıkardın. Sakin kalmaya devam et.")),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                ),
                child: Text(_currentStep < _steps.length - 1 ? "SIRADAKİ" : "TAMAMLA"),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class GroundingStep {
  final int count;
  final String instruction;
  final String subtitle;
  final IconData icon;

  GroundingStep({
    required this.count,
    required this.instruction,
    required this.subtitle,
    required this.icon,
  });
}
