import 'package:flutter/material.dart';
import 'module_preview_screen.dart';

class ModuleStudyForm extends StatefulWidget {
  const ModuleStudyForm({super.key});

  @override
  State<ModuleStudyForm> createState() => _ModuleStudyFormState();
}

class _ModuleStudyFormState extends State<ModuleStudyForm> {
  final _subjects = TextEditingController();
  final _examDate = TextEditingController();
  final _studyHours = TextEditingController();
  final _weakSubjects = TextEditingController();
  final _preferredTime = TextEditingController();

  @override
  void dispose() {
    _subjects.dispose();
    _examDate.dispose();
    _studyHours.dispose();
    _weakSubjects.dispose();
    _preferredTime.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        title: const Text("Student Study Planner"),
        backgroundColor: const Color(0xFF020617),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _field("Subject List", _subjects, icon: Icons.book, hint: "Math, History, Science..."),
            _field("Exam Date", _examDate, icon: Icons.event, hint: "YYYY-MM-DD or 'Next Month'"),
            _field("Study Hours per Day", _studyHours, icon: Icons.hourglass_bottom, hint: "e.g. 4 hours"),
            _field("Weak Subjects", _weakSubjects, icon: Icons.warning_amber_rounded, hint: "Subjects needing more time"),
            _field("Preferred Study Time", _preferredTime, icon: Icons.access_time, hint: "Morning / Evening / Night"),
            
            const SizedBox(height: 30),
            
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.greenAccent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ModulePreviewScreen(
                        moduleName: "Student Study Planner",
                        data: {
                          "Subjects": _subjects.text,
                          "Exam Date": _examDate.text,
                          "Study Hours": _studyHours.text,
                          "Weak Subjects": _weakSubjects.text,
                          "Preferred Time": _preferredTime.text,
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
          prefixIcon: Icon(icon, color: Colors.greenAccent),
          filled: true,
          fillColor: const Color(0xFF111C33),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        ),
      ),
    );
  }
}
