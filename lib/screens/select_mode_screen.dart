import 'package:flutter/material.dart';
import 'module_academic_form.dart';
import 'module_study_form.dart';
import 'module_personal_form.dart';
import 'module_fitness_form.dart';
import 'module_health_form.dart';

class SelectModeScreen extends StatelessWidget {
  const SelectModeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        title: const Text("Select Timetable Module"),
        backgroundColor: const Color(0xFF020617),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _moduleCard(
            context,
            title: "Academic Class Timetable",
            subtitle: "Efficiently allocate subjects, faculty, and periods for schools/colleges.",
            icon: Icons.school,
            color: Colors.blueAccent,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ModuleAcademicForm())),
          ),
          _moduleCard(
            context,
            title: "Student Study Planner",
            subtitle: "Personalized study schedule prioritizing weak subjects and exam dates.",
            icon: Icons.menu_book,
            color: Colors.greenAccent,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ModuleStudyForm())),
          ),
          _moduleCard(
            context,
            title: "Personal Daily Planner",
            subtitle: "Structured daily routines for productivity and work-life balance.",
            icon: Icons.calendar_today,
            color: Colors.orangeAccent,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ModulePersonalForm())),
          ),
          _moduleCard(
            context,
            title: "Fitness Timetable",
            subtitle: "Structured workout schedules based on your specific fitness goals.",
            icon: Icons.fitness_center,
            color: Colors.redAccent,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ModuleFitnessForm())),
          ),
          _moduleCard(
            context,
            title: "Health Routine Scheduler",
            subtitle: "Manage sleep, water, meals, and medication schedules.",
            icon: Icons.health_and_safety,
            color: Colors.tealAccent,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ModuleHealthForm())),
          ),
        ],
      ),
    );
  }

  Widget _moduleCard(BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      color: const Color(0xFF111C33),
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        leading: Icon(icon, color: color, size: 32),
        title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: Text(subtitle, style: const TextStyle(color: Colors.white70, fontSize: 14)),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.white54),
        onTap: onTap,
      ),
    );
  }
}
