import 'package:flutter/material.dart';
import '../Services/settings_service.dart';

class PinLockScreen extends StatefulWidget {
  final Widget nextScreen; // where to go after unlock
  const PinLockScreen({super.key, required this.nextScreen});

  @override
  State<PinLockScreen> createState() => _PinLockScreenState();
}

class _PinLockScreenState extends State<PinLockScreen> {
  final _ctrl = TextEditingController();
  final _settings = SettingsService();
  bool _loading = true;
  String? _savedPin;
  bool _hide = true;

  @override
  void initState() {
    super.initState();
    _loadPin();
  }

  Future<void> _loadPin() async {
    final pin = await _settings.getPin();
    if (!mounted) return;
    setState(() {
      _savedPin = pin;
      _loading = false;
    });
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.redAccent,
      ),
    );
  }

  Future<void> _unlock() async {
    final input = _ctrl.text.trim();
    if (input.isEmpty) return _snack("Enter PIN");

    if (_savedPin == null || _savedPin!.isEmpty) {
      // Safety fallback
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => widget.nextScreen),
      );
      return;
    }

    if (input != _savedPin) {
      _snack("Wrong PIN ❌");
      return;
    }

    // Correct PIN ✅
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => widget.nextScreen),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 40),
              const Icon(Icons.lock, size: 70, color: Color(0xFF38BDF8)),
              const SizedBox(height: 16),
              const Text(
                "App Locked",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              const Text(
                "Enter your PIN to continue",
                style: TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 30),

              TextField(
                controller: _ctrl,
                keyboardType: TextInputType.number,
                maxLength: 6,
                obscureText: _hide,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  counterStyle: const TextStyle(color: Colors.white54),
                  filled: true,
                  fillColor: const Color(0xFF111C33),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                  hintText: "Enter PIN",
                  hintStyle: const TextStyle(color: Colors.white54),
                  prefixIcon: const Icon(Icons.password, color: Colors.white70),
                  suffixIcon: IconButton(
                    onPressed: () => setState(() => _hide = !_hide),
                    icon: Icon(
                      _hide ? Icons.visibility : Icons.visibility_off,
                      color: Colors.white70,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 18),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF22C55E),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: _unlock,
                  child: const Text("UNLOCK"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
