import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../providers/theme_provider.dart';
import 'login_screen.dart';
import 'home_screen.dart';
import '../Services/settings_service.dart';
import 'pin_lock_screen.dart';

class SplashScreen extends StatefulWidget {
  final ThemeProvider themeProvider;

  const SplashScreen({
    super.key,
    required this.themeProvider,
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final Animation<double> _scale;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();

    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _scale = CurvedAnimation(parent: _c, curve: Curves.easeOutBack);
    _fade = CurvedAnimation(parent: _c, curve: Curves.easeIn);

    _c.forward();

    // Wait a bit, then route
    Timer(const Duration(seconds: 2), _goNext);
  }

  // ✅ UPDATED: CHECK APP LOCK HERE
  Future<void> _goNext() async {
    final user = FirebaseAuth.instance.currentUser;

    // Step 1: Decide normal screen
    Widget next = (user != null)
        ? HomeScreen(themeProvider: widget.themeProvider)
        : LoginScreen(themeProvider: widget.themeProvider);

    // Step 2: Check if PIN lock is enabled
    final settings = SettingsService();
    final pinEnabled = await settings.isPinEnabled();

    // Step 3: If enabled -> show pin screen first
    if (pinEnabled) {
      next = PinLockScreen(nextScreen: next);
    }

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => next),
    );
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Uses theme colors automatically (dark/light)
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: widget.themeProvider.isDark
                ? const [
              Color(0xFF020617),
              Color(0xFF0F172A),
              Color(0xFF020617),
            ]
                : const [
              Color(0xFFF8FAFC),
              Color(0xFFE2E8F0),
              Color(0xFFF8FAFC),
            ],
          ),
        ),
        child: Stack(
          children: [
            // subtle glow circle
            Positioned(
              top: -120,
              right: -120,
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF38BDF8).withOpacity(
                    widget.themeProvider.isDark ? 0.15 : 0.20,
                  ),
                ),
              ),
            ),

            // main content
            Center(
              child: FadeTransition(
                opacity: _fade,
                child: ScaleTransition(
                  scale: _scale,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // App Icon
                      Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF38BDF8).withOpacity(
                            widget.themeProvider.isDark ? 0.12 : 0.18,
                          ),
                          border: Border.all(
                            color: const Color(0xFF38BDF8).withOpacity(0.30),
                          ),
                        ),
                        child: const Icon(
                          Icons.schedule_rounded,
                          size: 70,
                          color: Color(0xFF38BDF8),
                        ),
                      ),



                      const SizedBox(height: 22),

                      Text(
                        "Smart Planner",
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                          color: widget.themeProvider.isDark
                              ? Colors.white
                              : const Color(0xFF0F172A),
                        ),
                      ),

                      const SizedBox(height: 6),

                      Text(
                        "Plan • Organize • Succeed",
                        style: TextStyle(
                          fontSize: 14,
                          color: widget.themeProvider.isDark
                              ? Colors.white70
                              : Colors.black54,
                        ),
                      ),

                      const SizedBox(height: 34),

                      const SizedBox(
                        width: 34,
                        height: 34,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // version text bottom
            Positioned(
              bottom: 22,
              left: 0,
              right: 0,
              child: Center(
                child: Text(
                  "v1.0.0",
                  style: TextStyle(
                    fontSize: 12,
                    letterSpacing: 0.8,
                    color: widget.themeProvider.isDark
                        ? Colors.white54
                        : Colors.black45,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
