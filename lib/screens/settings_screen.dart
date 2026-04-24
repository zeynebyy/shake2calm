import 'package:flutter/material.dart';
import 'package:shake2calm/services/storage_service.dart';
import 'package:shake2calm/screens/breathing_screen.dart';

class SettingsScreen extends StatefulWidget {
  final StorageService storage;

  const SettingsScreen({super.key, required this.storage});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late double _sensitivity;
  late bool _vibration;
  late String _breathingPattern;
  late TextEditingController _phoneController;
  late TextEditingController _crisisController;

  @override
  void initState() {
    super.initState();
    _sensitivity = widget.storage.shakeSensitivity;
    _vibration = widget.storage.vibrationEnabled;
    _breathingPattern = widget.storage.breathingPattern;
    // Dropdown çökmesini önlemek için kontrol
    if (!BreathingPattern.values.any((e) => e.name == _breathingPattern)) {
      _breathingPattern = BreathingPattern.p478.name;
    }
    _phoneController = TextEditingController(text: widget.storage.emergencyPhone);
    _crisisController = TextEditingController(text: widget.storage.crisisText);
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _crisisController.dispose();
    super.dispose();
  }

  Future<void> _saveAll() async {
    await widget.storage.setShakeSensitivity(_sensitivity);
    await widget.storage.setVibrationEnabled(_vibration);
    await widget.storage.setBreathingPattern(_breathingPattern);
    await widget.storage.setEmergencyPhone(_phoneController.text);
    await widget.storage.setCrisisText(_crisisController.text);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Ayarlar başarıyla kaydedildi."),
          backgroundColor: Colors.teal,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Ayarlar"),
        actions: [
          TextButton(
            onPressed: _saveAll,
            child: const Text("KAYDET", style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _buildSectionHeader("Sallama Hassasiyeti"),
          const SizedBox(height: 12),
          Card(
            elevation: 0,
            color: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Slider(
                    value: _sensitivity,
                    min: 5.0,
                    max: 30.0,
                    divisions: 5,
                    label: _sensitivity.toStringAsFixed(1),
                    onChanged: (val) {
                      setState(() => _sensitivity = val);
                    },
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Çok Hassas", style: TextStyle(fontSize: 12, color: Colors.grey)),
                        Text("Daha Sert", style: TextStyle(fontSize: 12, color: Colors.grey)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),
          _buildSectionHeader("Egzersiz ve Güvenlik"),
          const SizedBox(height: 12),
          Card(
            elevation: 0,
            color: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Column(
              children: [
                ListTile(
                  title: const Text("Nefes Tekniği"),
                  subtitle: const Text("Varsayılan egzersiz modu"),
                  trailing: DropdownButton<String>(
                    value: _breathingPattern,
                    underline: const SizedBox(),
                    onChanged: (String? newValue) {
                      if (newValue != null) {
                        setState(() => _breathingPattern = newValue);
                      }
                    },
                    items: BreathingPattern.values.map<DropdownMenuItem<String>>((BreathingPattern value) {
                      return DropdownMenuItem<String>(
                        value: value.name,
                        child: Text(value.label),
                      );
                    }).toList(),
                  ),
                ),
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Acil Durum Numarası", style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(
                          hintText: "Örn: 05551234567",
                          prefixIcon: const Icon(Icons.phone),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          _buildSectionHeader("Kriz Kartı Metni"),
          const SizedBox(height: 12),
          Card(
            elevation: 0,
            color: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                controller: _crisisController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: "Kriz anında gösterilecek mesaj...",
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
          _buildSectionHeader("Erişilebilirlik"),
          const SizedBox(height: 12),
          SwitchListTile(
            title: const Text("Titreşim"),
            subtitle: const Text("Egzersizlerde haptik geri bildirim"),
            value: _vibration,
            activeColor: Colors.teal,
            onChanged: (val) {
              setState(() => _vibration = val);
            },
          ),
          const SizedBox(height: 32),
          _buildSectionHeader("Geliştirici Araçları"),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.pop(context); // Ayarlardan çık
              // Sallama olmuş gibi davran (Homing to main.dart logic)
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => BreathingScreen(
                    pattern: BreathingPattern.fromString(widget.storage.breathingPattern),
                  ),
                ),
              );
            },
            icon: const Icon(Icons.bug_report),
            label: const Text("SALLAMA SİMÜLASYONU (TEST)"),
          ),
          const SizedBox(height: 40),
          ElevatedButton(
            onPressed: _saveAll,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              backgroundColor: Colors.teal,
            ),
            child: const Text("TÜMÜNÜ KAYDET"),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title.toUpperCase(),
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.bold,
        color: Colors.blueGrey,
        letterSpacing: 1.1,
      ),
    );
  }
}
