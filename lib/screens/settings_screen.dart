import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:audioplayers/audioplayers.dart';

import '../providers/theme_provider.dart';
import '../Services/settings_service.dart';

class SettingsScreen extends StatefulWidget {
  final ThemeProvider themeProvider;
  const SettingsScreen({super.key, required this.themeProvider});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _settings = SettingsService();
  final _audioPlayer = AudioPlayer();
  bool _pinEnabled = false;
  bool _remindersEnabled = true;
  bool _loading = true;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (!mounted) return;
      setState(() {
        _isPlaying = state == PlayerState.playing;
      });
    });
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    final pin = await _settings.isPinEnabled();
    final rem = await _settings.isRemindersEnabled();
    if (!mounted) return;
    setState(() {
      _pinEnabled = pin;
      _remindersEnabled = rem;
      _loading = false;
    });
  }

  void _snack(String msg, {bool ok = true}) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: ok ? const Color(0xFF22C55E) : Colors.redAccent,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _toggleSound() async {
    if (_isPlaying) {
      await _audioPlayer.stop();
    } else {
      try {
        await _audioPlayer.play(AssetSource('sounds/reminder_sound.mp3'));
        _snack("Playing: reminder_sound.mp3 🔊");
      } catch (e) {
        _snack("Sound file missing in assets/sounds/", ok: false);
      }
    }
  }

  Future<void> _toggleReminders(bool value) async {
    await _settings.setRemindersEnabled(value);
    setState(() => _remindersEnabled = value);
    _snack(value ? "Reminders Enabled 🔔" : "Reminders Disabled 🔕");
  }

  Future<void> _clearSettings() async {
    final yes = await _confirm(
      title: "Clear Settings",
      message: "This will reset theme + app lock settings.\nAre you sure?",
      yesText: "Clear",
      danger: true,
    );
    if (yes != true) return;

    await _settings.clearAll();
    await widget.themeProvider.setThemeMode(ThemeMode.dark);

    if (!mounted) return;
    setState(() {
      _pinEnabled = false;
      _remindersEnabled = true;
    });
    _snack("Settings reset ✅");
  }

  // ------------------ SECURITY ------------------

  Future<void> _togglePin(bool value) async {
    if (value == true) {
      final pin = await _askPin();
      if (pin == null) return;

      await _settings.setPin(pin);
      await _settings.setPinEnabled(true);

      if (!mounted) return;
      setState(() => _pinEnabled = true);
      _snack("App Lock enabled ✅");
    } else {
      final yes = await _confirm(
        title: "Disable App Lock",
        message: "Are you sure you want to disable App Lock?",
        yesText: "Disable",
        danger: true,
      );
      if (yes != true) return;

      await _settings.setPinEnabled(false);
      if (!mounted) return;
      setState(() => _pinEnabled = false);
      _snack("App Lock disabled");
    }
  }

  Future<String?> _askPin() async {
    final ctrl = TextEditingController();
    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return AlertDialog(
          backgroundColor: const Color(0xFF020617),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text("Set PIN", style: TextStyle(color: Colors.white)),
          content: TextField(
            controller: ctrl,
            keyboardType: TextInputType.number,
            maxLength: 6,
            obscureText: true,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              hintText: "Enter 4-6 digit PIN",
              hintStyle: TextStyle(color: Colors.white54),
              counterStyle: TextStyle(color: Colors.white54),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, null),
              child: const Text("Cancel", style: TextStyle(color: Colors.white70)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF38BDF8)),
              onPressed: () {
                final pin = ctrl.text.trim();
                if (pin.length < 4) {
                  _snack("PIN must be at least 4 digits", ok: false);
                  return;
                }
                Navigator.pop(context, pin);
              },
              child: const Text("Save"),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteAccount() async {
    final yes = await _confirm(
      title: "Delete Account",
      message: "This will permanently delete your account and your data.",
      yesText: "Delete",
      danger: true,
    );

    if (yes != true) return;

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;
      await FirebaseFirestore.instance.collection("users").doc(user.uid).delete();
      await user.delete();
      if (!mounted) return;
      _snack("Account deleted ✅");
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      _snack("Delete failed: $e", ok: false);
    }
  }

  // ------------------ UI ------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        title: const Text("Settings"),
        backgroundColor: const Color(0xFF020617),
      ),
      body: _loading 
      ? const Center(child: CircularProgressIndicator())
      : ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _sectionTitle("Appearance"),
          _card(
            children: [
              ListTile(
                leading: const Icon(Icons.brightness_6, color: Color(0xFF38BDF8)),
                title: const Text("Theme Mode"),
                subtitle: const Text("Dark (Recommended) / Light"),
                trailing: DropdownButton<ThemeMode>(
                  dropdownColor: const Color(0xFF111C33),
                  value: widget.themeProvider.themeMode,
                  items: const [
                    DropdownMenuItem(value: ThemeMode.dark, child: Text("Dark")),
                    DropdownMenuItem(value: ThemeMode.light, child: Text("Light")),
                  ],
                  onChanged: (m) async {
                    if (m == null) return;
                    await widget.themeProvider.setThemeMode(m);
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),
          _sectionTitle("Notifications & Sound"),
          _card(
            children: [
              ListTile(
                leading: const Icon(Icons.notifications_active, color: Colors.blueAccent),
                title: const Text("Enable Reminders"),
                subtitle: const Text("Allow app to send task alerts"),
                trailing: Switch(
                  value: _remindersEnabled,
                  onChanged: _toggleReminders,
                ),
              ),
              ListTile(
                leading: const Icon(Icons.volume_up, color: Colors.blueAccent),
                title: const Text("Default Reminder Sound"),
                subtitle: Text(_isPlaying ? "Click to stop sound" : "Click to play sample"),
                onTap: _toggleSound,
                trailing: Icon(
                  _isPlaying ? Icons.stop_circle : Icons.play_circle_outline, 
                  color: _isPlaying ? Colors.redAccent : Colors.white24,
                  size: 28,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),
          _sectionTitle("Security"),
          _card(
            children: [
              ListTile(
                leading: const Icon(Icons.lock, color: Colors.tealAccent),
                title: const Text("App Lock"),
                subtitle: const Text("PIN lock (offline)"),
                trailing: Switch(
                  value: _pinEnabled,
                  onChanged: _togglePin,
                ),
              ),
              ListTile(
                leading: const Icon(Icons.person_remove, color: Colors.redAccent),
                title: const Text("Delete Account"),
                subtitle: const Text("Permanently delete your account"),
                onTap: _deleteAccount,
              ),
            ],
          ),

          const SizedBox(height: 16),
          _sectionTitle("System"),
          _card(
            children: [
              ListTile(
                leading: const Icon(Icons.delete_sweep, color: Colors.orange),
                title: const Text("Clear All Data"),
                subtitle: const Text("Reset all local settings"),
                onTap: _clearSettings,
              ),
              const ListTile(
                leading: Icon(Icons.info_outline, color: Color(0xFF38BDF8)),
                title: Text("Version"),
                subtitle: Text("1.0.0"),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 10, top: 6),
    child: Text(t, style: const TextStyle(fontSize: 14, color: Colors.white70, fontWeight: FontWeight.bold)),
  );

  Widget _card({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF111C33),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(children: children),
    );
  }

  Future<bool?> _confirm({required String title, required String message, required String yesText, bool danger = false}) {
    return showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF020617),
        title: Text(title, style: const TextStyle(color: Colors.white)),
        content: Text(message, style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancel")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: danger ? Colors.redAccent : Colors.blueAccent),
            onPressed: () => Navigator.pop(context, true),
            child: Text(yesText),
          ),
        ],
      ),
    );
  }
}
