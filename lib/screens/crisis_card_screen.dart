import 'package:flutter/material.dart';
import 'package:shake2calm/services/storage_service.dart';
import 'package:shake2calm/services/tts_service.dart';

class CrisisCardScreen extends StatefulWidget {
  final StorageService storage;

  const CrisisCardScreen({super.key, required this.storage});

  @override
  State<CrisisCardScreen> createState() => _CrisisCardScreenState();
}

class _CrisisCardScreenState extends State<CrisisCardScreen> {
  late TextEditingController _controller;
  bool _isEditing = false;
  final TTSService _ttsService = TTSService();
  bool _isSpeaking = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.storage.crisisText);
    _initTTS();
  }

  Future<void> _initTTS() async {
    await _ttsService.init();
    // Otomatik olarak oku
    _speak();
  }

  Future<void> _speak() async {
    setState(() => _isSpeaking = true);
    await _ttsService.speak(_controller.text);
    if (mounted) setState(() => _isSpeaking = false);
  }

  Future<void> _stop() async {
    await _ttsService.stop();
    setState(() => _isSpeaking = false);
  }

  @override
  void dispose() {
    _ttsService.stop();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("KRİZ KARTI"),
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.check : Icons.edit),
            onPressed: () {
              if (_isEditing) {
                widget.storage.setCrisisText(_controller.text);
              }
              setState(() => _isEditing = !_isEditing);
            },
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(color: Colors.red.shade700, width: 4),
                ),
                child: _isEditing
                    ? TextField(
                        controller: _controller,
                        maxLines: 6,
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87),
                        decoration: const InputDecoration(border: InputBorder.none),
                      )
                    : Column(
                        children: [
                          Text(
                            _controller.text,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.red.shade900,
                            ),
                          ),
                          const SizedBox(height: 20),
                          IconButton.filled(
                            onPressed: _isSpeaking ? _stop : _speak,
                            icon: Icon(_isSpeaking ? Icons.stop : Icons.volume_up, size: 32),
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.red.shade700,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ],
                      ),
              ),
              const SizedBox(height: 40),
              const Icon(Icons.info_outline, color: Colors.grey, size: 32),
              const SizedBox(height: 12),
              const Text(
                "Bu ekranı kriz anında çevrenizdeki\nkişilere gösterebilirsiniz.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey, height: 1.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
