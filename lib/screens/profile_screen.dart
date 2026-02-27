import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool loading = true;
  bool editing = false;
  bool saving = false;

  String name = "";
  String email = "";

  int totalTimetables = 0;
  DateTime? lastGeneratedAt;

  final _nameCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      // 1) user doc
      final userDoc = await FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .get();

      // 2) timetables count + last createdAt
      final ttQuery = await FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .collection("timetables")
          .orderBy("createdAt", descending: true)
          .get();

      final count = ttQuery.docs.length;

      DateTime? last;
      if (ttQuery.docs.isNotEmpty) {
        final data = ttQuery.docs.first.data();
        final ts = data["createdAt"];
        if (ts is Timestamp) last = ts.toDate();
      }

      if (!mounted) return;
      setState(() {
        name = (userDoc.data()?["name"] ?? "User").toString();
        email = user.email ?? "";
        totalTimetables = count;
        lastGeneratedAt = last;
        _nameCtrl.text = name;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => loading = false);
      _showNiceSnack("Failed to load profile ❌", isError: true);
    }
  }

  void _showNiceSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? Colors.redAccent : const Color(0xFF22C55E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        content: Row(
          children: [
            Icon(isError ? Icons.error_outline : Icons.check_circle_outline,
                color: Colors.white),
            const SizedBox(width: 10),
            Expanded(child: Text(msg)),
          ],
        ),
      ),
    );
  }

  Future<void> _saveName() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final newName = _nameCtrl.text.trim();
    if (newName.isEmpty) {
      _showNiceSnack("Name can't be empty ❌", isError: true);
      return;
    }

    setState(() => saving = true);

    try {
      await FirebaseFirestore.instance.collection("users").doc(user.uid).set(
        {"name": newName},
        SetOptions(merge: true),
      );

      if (!mounted) return;

      setState(() {
        name = newName;
        editing = false;
      });

      _showNiceSnack("✅ Name updated!");
      Navigator.pop(context, true); // optional: tell HomeScreen to refresh
    } catch (e) {
      if (!mounted) return;
      _showNiceSnack("Update failed. Try again ❌", isError: true);
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final df = DateFormat("dd MMM yyyy, hh:mm a");

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        title: const Text("My Profile"),
        backgroundColor: const Color(0xFF020617),
        actions: [
          IconButton(
            icon: Icon(editing ? Icons.close : Icons.edit),
            onPressed: () {
              setState(() {
                editing = !editing;
                _nameCtrl.text = name;
              });
            },
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Top Card (no profile picture)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFF111C33),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Account",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Name + edit field
                  if (!editing)
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    )
                  else
                    TextField(
                      controller: _nameCtrl,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: "Enter your name",
                        hintStyle: const TextStyle(color: Colors.white54),
                        filled: true,
                        fillColor: const Color(0xFF1E293B),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),

                  const SizedBox(height: 8),

                  Text(
                    email,
                    style: const TextStyle(color: Colors.white70),
                  ),

                  if (editing) ...[
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF38BDF8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: saving ? null : _saveName,
                        icon: saving
                            ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                            : const Icon(Icons.save),
                        label: Text(saving ? "Saving..." : "Save Name"),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Stats Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFF111C33),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Your Stats",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _statRow(
                    icon: Icons.schedule,
                    title: "Total timetables generated",
                    value: totalTimetables.toString(),
                  ),
                  const SizedBox(height: 12),
                  _statRow(
                    icon: Icons.calendar_month,
                    title: "Last generated",
                    value: lastGeneratedAt == null
                        ? "Not yet"
                        : df.format(lastGeneratedAt!),
                  ),
                ],
              ),
            ),

            const Spacer(),

            // Refresh button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white24),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: _loadProfile,
                icon: const Icon(Icons.refresh),
                label: const Text("Refresh"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statRow({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF38BDF8)),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(color: Colors.white70),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
