import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shake2calm/screens/breathing_screen.dart';
import 'package:shake2calm/screens/crisis_card_screen.dart';
import 'package:shake2calm/screens/settings_screen.dart';
import 'package:shake2calm/screens/grounding_screen.dart';
import 'package:shake2calm/services/storage_service.dart';
import 'package:shake2calm/services/tts_service.dart';
import 'package:shake2calm/widgets/glass_card.dart';
import 'package:shake2calm/screens/heartbeat_screen.dart';
import 'package:shake2calm/services/flashlight_service.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

class HomeScreen extends StatefulWidget {
  final StorageService storage;
  final VoidCallback? onSettingsReturn;

  const HomeScreen({super.key, required this.storage, this.onSettingsReturn});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _bgController;
  final TTSService _ttsService = TTSService();
  final FlashlightService _flashlightService = FlashlightService();
  bool _isSOSActive = false;

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat(reverse: true);
    _ttsService.init();
  }

  @override
  void dispose() {
    _bgController.dispose();
    super.dispose();
  }

  Future<void> _shareLocation(BuildContext context) async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      _showSnackBar(context, "Lütfen konum servisini açın.");
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        _showSnackBar(context, "Konum izni reddedildi.");
        return;
      }
    }

    try {
      Position position = await Geolocator.getCurrentPosition();
      final String googleMapsUrl =
          "https://www.google.com/maps/search/?api=1&query=${position.latitude},${position.longitude}";
      
      final phone = widget.storage.emergencyPhone;
      final String message = "Yardıma ihtiyacım var. Konumum: $googleMapsUrl";
      final Uri smsUri = Uri.parse("sms:$phone?body=${Uri.encodeComponent(message)}");

      if (await canLaunchUrl(smsUri)) {
        await launchUrl(smsUri);
      } else {
        await launchUrl(Uri.parse(googleMapsUrl));
      }
    } catch (e) {
      _showSnackBar(context, "Konum paylaşılamadı: $e");
    }
  }

  Future<void> _makeEmergencyCall(BuildContext context) async {
    final phone = widget.storage.emergencyPhone;
    if (phone.isEmpty) {
      _showSnackBar(context, "Lütfen ayarlardan bir acil durum numarası belirleyin.");
      return;
    }

    _showSnackBar(context, "Acil durum protokolü başlatılıyor...");
    
    // 1. Asistan Duyurusu (Kullanıcıya)
    await _ttsService.speak("Acil yardım protokolü başlatılıyor. Konumunuz hazırlanıyor.");

    // 2. Konum Al ve SMS Hazırla
    Position? position;
    try {
      position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
    } catch (e) {
      // Konum alınamazsa da devam et ama uyar
    }

    String smsBody = "ACİL DURUM! Şu an panik atak geçiriyorum ve konuşamıyorum. Lütfen bana yardım edin.";
    if (position != null) {
      final String googleMapsUrl = "https://www.google.com/maps/search/?api=1&query=${position.latitude},${position.longitude}";
      smsBody += "\nGüncel Konumum: $googleMapsUrl";
    }

    final Uri callUri = Uri.parse("tel:$phone");
    final Uri smsUri = Uri.parse("sms:$phone?body=${Uri.encodeComponent(smsBody)}");

    // 3. Önce SMS
    if (await canLaunchUrl(smsUri)) {
      await launchUrl(smsUri);
    }

    // 4. Sonra Arama
    // SMS'ten dönünce aramayı başlat
    Future.delayed(const Duration(seconds: 1), () async {
      try {
        if (await canLaunchUrl(callUri)) {
          await launchUrl(callUri, mode: LaunchMode.externalApplication);
          // Arama başladıysa asistan diyaloğunu göster
          _showAssistantDialog();
        } else {
          // Bazı cihazlarda canLaunchUrl tel için false dönebilir, direkt dene
          await launchUrl(callUri, mode: LaunchMode.externalApplication);
          _showAssistantDialog();
        }
      } catch (e) {
        _showSnackBar(context, "Arama başlatılamadı: $e");
      }
    });
  }

  void _showAssistantDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text("Asistan Devrede"),
        content: const Text(
          "Eğer konuşamıyorsanız, 'SESLİ MESAJI ÇAL' butonuna basarak "
          "telefonunuzun hoparlöründen durumu karşı tarafa bildirebilirsiniz.",
          textAlign: TextAlign.center,
        ),
        actions: [
          ElevatedButton.icon(
            onPressed: () {
              _ttsService.speak(
                "Dikkat! Bu bir otomatik acil durum mesajıdır. "
                "Şu an yanınızdaki kişi şiddetli bir panik atak geçiriyor ve konuşamıyor. "
                "Lütfen sakin kalın ve ona yardım edin. Konumu size SMS olarak gönderildi."
              );
            },
            icon: const Icon(Icons.volume_up),
            label: const Text("SESLİ MESAJI ÇAL"),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.all(16),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("KAPAT"),
          ),
        ],
      ),
    );
  }

  void _toggleSOS() {
    setState(() => _isSOSActive = !_isSOSActive);
    if (_isSOSActive) {
      _flashlightService.startSOS();
      _showSnackBar(context, "SOS Feneri Aktif (Mors Kodu)");
    } else {
      _flashlightService.stopSOS();
    }
  }

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _bgController,
        builder: (context, child) {
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Theme.of(context).colorScheme.background,
                  Color.lerp(
                    Theme.of(context).colorScheme.primary.withOpacity(0.05),
                    Theme.of(context).colorScheme.secondary.withOpacity(0.2),
                    _bgController.value,
                  )!,
                ],
              ),
            ),
            child: child,
          );
        },
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Merhaba,", style: Theme.of(context).textTheme.bodyLarge),
                        Text("Sakinleşmeye Hazır mısın?", style: Theme.of(context).textTheme.headlineMedium),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.settings_outlined),
                      onPressed: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => SettingsScreen(storage: widget.storage)),
                        );
                        widget.onSettingsReturn?.call();
                        setState(() {}); // Ana sayfayı da yenile (örn: seçili nefes modu metni)
                      },
                    ),
                  ],
                ).animate().fadeIn(duration: 600.ms).slideX(begin: -0.1),
                const SizedBox(height: 30),
                Expanded(
                  child: ListView(
                    children: [
                      _buildMenuCard(
                        context,
                        title: "Nefes Egzersizi",
                        subtitle: "${widget.storage.breathingPattern} Tekniği",
                        icon: Icons.air,
                        color: Theme.of(context).colorScheme.primary,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => BreathingScreen(
                              pattern: BreathingPattern.fromString(widget.storage.breathingPattern),
                            ),
                          ),
                        ),
                      ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1),
                      const SizedBox(height: 16),
                      _buildMenuCard(
                        context,
                        title: "Topraklama",
                        subtitle: "5-4-3-2-1 Tekniği",
                        icon: Icons.grid_view_rounded,
                        color: Colors.purple.shade600,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const GroundingScreen()),
                        ),
                      ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1),
                      const SizedBox(height: 16),
                      _buildMenuCard(
                        context,
                        title: "Kriz Kartı",
                        subtitle: "Etrafındakilere durumu açıkla",
                        icon: Icons.contact_emergency,
                        color: Colors.orange.shade700,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => CrisisCardScreen(storage: widget.storage)),
                        ),
                      ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildSmallActionCard(
                              context,
                              title: "Konum",
                              icon: Icons.location_on,
                              color: Colors.blue.shade700,
                              onTap: () => _shareLocation(context),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildSmallActionCard(
                              context,
                              title: "Acil Arama",
                              icon: Icons.phone_forwarded,
                              color: Colors.red.shade700,
                              onTap: () => _makeEmergencyCall(context),
                            ),
                          ),
                        ],
                      ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildSmallActionCard(
                              context,
                              title: "Kalp Ritmi",
                              icon: Icons.favorite,
                              color: Colors.pink.shade400,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => const HeartbeatScreen()),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildSmallActionCard(
                              context,
                              title: _isSOSActive ? "SOS DURDUR" : "SOS FENER",
                              icon: _isSOSActive ? Icons.flashlight_off : Icons.flashlight_on,
                              color: _isSOSActive ? Colors.red : Colors.orange.shade800,
                              onTap: _toggleSOS,
                            ),
                          ),
                        ],
                      ).animate().fadeIn(delay: 450.ms).slideY(begin: 0.1),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: GlassCard(
                      color: Theme.of(context).colorScheme.primary,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.vibration, color: Theme.of(context).colorScheme.primary),
                          const SizedBox(width: 12),
                          const Text("Sallama Modu Aktif", style: TextStyle(fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
                ).animate().fadeIn(delay: 700.ms),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMenuCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
                child: Icon(icon, color: color, size: 32),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    Text(subtitle, style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.grey.shade400),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSmallActionCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 0,
      color: color,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Column(
            children: [
              Icon(icon, color: Colors.white, size: 28),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
