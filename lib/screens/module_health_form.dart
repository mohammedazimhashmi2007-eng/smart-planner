import 'package:flutter/material.dart';
import 'module_preview_screen.dart';

class ModuleHealthForm extends StatefulWidget {
  const ModuleHealthForm({super.key});

  @override
  State<ModuleHealthForm> createState() => _ModuleHealthFormState();
}

class _ModuleHealthFormState extends State<ModuleHealthForm> {
  final _sleepGoal = TextEditingController();
  final _waterGoal = TextEditingController();
  final _mealTiming = TextEditingController();
  final _medicationTime = TextEditingController();
  final _reminderInterval = TextEditingController();

  @override
  void dispose() {
    _sleepGoal.dispose();
    _waterGoal.dispose();
    _mealTiming.dispose();
    _medicationTime.dispose();
    _reminderInterval.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        title: const Text("Health Routine Scheduler"),
        backgroundColor: const Color(0xFF020617),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _field("Sleep Goal", _sleepGoal, icon: Icons.bedtime, hint: "e.g. 8 hours (11 PM - 7 AM)"),
            _field("Water Intake Goal", _waterGoal, icon: Icons.water_drop, hint: "e.g. 3 Liters / 8 glasses"),
            _field("Meal Timing", _mealTiming, icon: Icons.restaurant, hint: "Breakfast, Lunch, Dinner times"),
            _field("Medication Time", _medicationTime, icon: Icons.medical_services, hint: "e.g. 8 AM, 2 PM, 9 PM"),
            _field("Reminder Interval", _reminderInterval, icon: Icons.notifications_active, hint: "e.g. Every 2 hours"),
            
            const SizedBox(height: 30),
            
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.tealAccent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ModulePreviewScreen(
                        moduleName: "Health Routine Scheduler",
                        data: {
                          "Sleep Goal": _sleepGoal.text,
                          "Water Intake Goal": _waterGoal.text,
                          "Meal Timing": _mealTiming.text,
                          "Medication Time": _medicationTime.text,
                          "Reminder Interval": _reminderInterval.text,
                        },
                      ),
                    ),
                  );
                },
                child: const Text("PROCEED TO PREVIEW", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF020617))),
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
          prefixIcon: Icon(icon, color: Colors.tealAccent),
          filled: true,
          fillColor: const Color(0xFF111C33),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        ),
      ),
    );
  }
}
