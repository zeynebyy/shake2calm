import 'package:torch_light/torch_light.dart';

class FlashlightService {
  bool _isSOSActive = false;

  Future<void> startSOS() async {
    _isSOSActive = true;
    while (_isSOSActive) {
      // S (...)
      await _blink(3, 200);
      await Future.delayed(const Duration(milliseconds: 400));
      // O (---)
      await _blink(3, 600);
      await Future.delayed(const Duration(milliseconds: 400));
      // S (...)
      await _blink(3, 200);
      await Future.delayed(const Duration(milliseconds: 2000));
    }
  }

  void stopSOS() {
    _isSOSActive = false;
    TorchLight.disableTorch();
  }

  Future<void> _blink(int count, int durationMs) async {
    for (int i = 0; i < count; i++) {
      if (!_isSOSActive) break;
      try {
        await TorchLight.enableTorch();
        await Future.delayed(Duration(milliseconds: durationMs));
        await TorchLight.disableTorch();
        await Future.delayed(const Duration(milliseconds: 200));
      } catch (e) {
        _isSOSActive = false;
      }
    }
  }
}
