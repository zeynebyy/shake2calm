import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shake2calm/screens/home_screen.dart';
import 'package:shake2calm/screens/breathing_screen.dart';
import 'package:shake2calm/services/shake_service.dart';
import 'package:shake2calm/services/storage_service.dart';
import 'package:shake2calm/screens/settings_screen.dart';
import 'package:shake2calm/theme/app_theme.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Storage initialization
  final storage = StorageService();
  await storage.init();

  // Shake Service initialization
  final shakeService = ShakeService();

  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  
  runApp(Shake2CalmApp(storage: storage, shakeService: shakeService));
}

class Shake2CalmApp extends StatefulWidget {
  final StorageService storage;
  final ShakeService shakeService;

  const Shake2CalmApp({
    super.key,
    required this.storage,
    required this.shakeService,
  });

  @override
  State<Shake2CalmApp> createState() => _Shake2CalmAppState();
}

class _Shake2CalmAppState extends State<Shake2CalmApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    _initShakeDetection();
  }

  void _initShakeDetection() {
    widget.shakeService.startListening(
      threshold: widget.storage.shakeSensitivity,
      onShake: () {
        _handleShakeAction();
      },
    );
  }

  Future<void> _handleShakeAction() async {
    // 1. Önce Nefes Ekranına Geç (Gecikme olmaması için)
    _navigatorKey.currentState?.push(
      MaterialPageRoute(
        builder: (context) => BreathingScreen(
          pattern: BreathingPattern.fromString(widget.storage.breathingPattern),
        ),
      ),
    );

    // 2. Arka planda konumu al ve SMS hazırla
    final phone = widget.storage.emergencyPhone;
    if (phone.isNotEmpty) {
      try {
        Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
          timeLimit: const Duration(seconds: 5),
        );
        
        final String googleMapsUrl = "https://www.google.com/maps/search/?api=1&query=${position.latitude},${position.longitude}";
        final String smsBody = "ACİL DURUM! Telefonumu salladım, yardıma ihtiyacım olabilir. Konumum: $googleMapsUrl";
        final Uri smsUri = Uri.parse("sms:$phone?body=${Uri.encodeComponent(smsBody)}");

        if (await canLaunchUrl(smsUri)) {
          await launchUrl(smsUri);
        }
      } catch (e) {
        // Konum alınamazsa veya hata olursa sessizce devam et
      }
    }
  }

  void _goToSettings() async {
    await _navigatorKey.currentState?.push(
      MaterialPageRoute(builder: (context) => SettingsScreen(storage: widget.storage)),
    );
    // Ayarlardan dönünce hassasiyeti ve diğer ayarları güncelle
    _initShakeDetection();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Shake2Calm',
      navigatorKey: _navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: HomeScreen(
        storage: widget.storage,
        onSettingsReturn: _initShakeDetection, // Home screen might need this too
      ),
    );
  }
}
