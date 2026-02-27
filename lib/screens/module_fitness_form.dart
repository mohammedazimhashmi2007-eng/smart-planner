import 'package:flutter/material.dart';
import 'module_preview_screen.dart';

class ModuleFitnessForm extends StatefulWidget {
  const ModuleFitnessForm({super.key});

  @override
  State<ModuleFitnessForm> createState() => _ModuleFitnessFormState();
}

class _ModuleFitnessFormState extends State<ModuleFitnessForm> {
  final _goal = TextEditingController();
  final _daysPerWeek = TextEditingController();
  final _duration = TextEditingController();
  final _experience = TextEditingController();

  @override
  void dispose() {
    _goal.dispose();
    _daysPerWeek.dispose();
    _duration.dispose();
    _experience.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        title: const Text("Fitness Timetable"),
        backgroundColor: const Color(0xFF020617),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _field("Fitness Goal", _goal, icon: Icons.track_changes, hint: "Weight Loss / Muscle Gain / General Fitness"),
            _field("Days available per week", _daysPerWeek, icon: Icons.calendar_today, hint: "e.g. 4 days"),
            _field("Workout duration per day", _duration, icon: Icons.timer, hint: "e.g. 45-60 minutes"),
            _field("Experience Level", _experience, icon: Icons.star_half, hint: "Beginner / Intermediate / Advanced"),
            
            const SizedBox(height: 30),
            
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ModulePreviewScreen(
                        moduleName: "Fitness Timetable",
                        data: {
                          "Fitness Goal": _goal.text,
                          "Days Available": _daysPerWeek.text,
                          "Duration": _duration.text,
                          "Experience Level": _experience.text,
                        },
                      ),
                    ),
                  );
                },
                child: const Text("PROCEED TO PREVIEW", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _field(String label, TextEditingController c, {required IconData icon, String? hint, int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: c,
        maxLines: maxLines,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white30),
          labelStyle: const TextStyle(color: Colors.white70),
          prefixIcon: Icon(icon, color: Colors.redAccent),
          filled: true,
          fillColor: const Color(0xFF111C33),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        ),
      ),
    );
  }
}
