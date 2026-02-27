import 'package:flutter/material.dart';
import 'module_preview_screen.dart';

class ModulePersonalForm extends StatefulWidget {
  const ModulePersonalForm({super.key});

  @override
  State<ModulePersonalForm> createState() => _ModulePersonalFormState();
}

class _ModulePersonalFormState extends State<ModulePersonalForm> {
  final _wakeUpTime = TextEditingController();
  final _sleepTime = TextEditingController();
  final _taskList = TextEditingController();
  final _workHours = TextEditingController();
  final _breakPreference = TextEditingController();

  @override
  void dispose() {
    _wakeUpTime.dispose();
    _sleepTime.dispose();
    _taskList.dispose();
    _workHours.dispose();
    _breakPreference.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        title: const Text("Personal Daily Planner"),
        backgroundColor: const Color(0xFF020617),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _field("Wake-up Time", _wakeUpTime, icon: Icons.wb_sunny, hint: "e.g. 6:30 AM"),
            _field("Sleep Time", _sleepTime, icon: Icons.nightlight_round, hint: "e.g. 10:30 PM"),
            _field("Task List", _taskList, icon: Icons.list_alt, hint: "Emails, Meetings, Grocery, Gym...", maxLines: 4),
            _field("Work Hours", _workHours, icon: Icons.work, hint: "e.g. 9 AM - 5 PM"),
            _field("Break Preference", _breakPreference, icon: Icons.coffee, hint: "e.g. 15 min every 2 hours"),
            
            const SizedBox(height: 30),
            
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orangeAccent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ModulePreviewScreen(
                        moduleName: "Personal Daily Planner",
                        data: {
                          "Wake-up Time": _wakeUpTime.text,
                          "Sleep Time": _sleepTime.text,
                          "Task List": _taskList.text,
                          "Work Hours": _workHours.text,
                          "Break Preference": _breakPreference.text,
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
          prefixIcon: Icon(icon, color: Colors.orangeAccent),
          filled: true,
          fillColor: const Color(0xFF111C33),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        ),
      ),
    );
  }
}
