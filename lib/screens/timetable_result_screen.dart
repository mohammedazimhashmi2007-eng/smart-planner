import 'dart:convert';
import 'package:flutter/material.dart';
import '../Services/timetable_service.dart';

class TimetableResultScreen extends StatelessWidget {
  final Map<String, dynamic> timetableData;
  final String title;

  const TimetableResultScreen({
    super.key,
    required this.timetableData,
    required this.title,
  });

  Future<void> _save(BuildContext context) async {
    try {
      final jsonString = jsonEncode(timetableData);

      await TimetableService().saveTimetable(
        title: title,
        timetableText: jsonString,
      );

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF111C33),
          content: Row(
            children: const [
              Icon(Icons.check_circle, color: Colors.greenAccent),
              SizedBox(width: 10),
              Expanded(child: Text("Saved to My Timetables ✅")),
            ],
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Save failed: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // ✅ Works with BOTH:
    // Class timetable: { "timetable": { "Monday": [ {time, subject, teacher} ] } }
    // Personal planner: { "days": { "Monday": [ {time, task} ] } }
    final Map<String, dynamic> schedule =
        (timetableData["timetable"] as Map?)?.cast<String, dynamic>() ??
            (timetableData["days"] as Map?)?.cast<String, dynamic>() ??
            {};

    final days = schedule.keys.toList();

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        title: const Text("Generated Timetable"),
        backgroundColor: const Color(0xFF020617),
        actions: [
          IconButton(
            tooltip: "Save",
            onPressed: () => _save(context),
            icon: const Icon(Icons.bookmark_add),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF111C33),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.auto_awesome, color: Colors.blueAccent),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  )
                ],
              ),
            ),
            const SizedBox(height: 12),

            Expanded(
              child: days.isEmpty
                  ? const Center(
                child: Text(
                  "No schedule data generated.",
                  style: TextStyle(color: Colors.white70),
                ),
              )
                  : ListView.separated(
                itemCount: days.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final day = days[index];
                  final items = (schedule[day] as List?) ?? [];

                  return Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white10),
                    ),
                    child: ExpansionTile(
                      collapsedIconColor: Colors.white70,
                      iconColor: Colors.blueAccent,
                      title: Text(
                        day,
                        style: const TextStyle(
                          color: Colors.blueAccent,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      children: items.map<Widget>((raw) {
                        final m = (raw as Map).cast<String, dynamic>();

                        // ✅ If personal planner
                        final task = m["task"]?.toString();
                        if (task != null && task.trim().isNotEmpty) {
                          return ListTile(
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.greenAccent.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.check_circle_outline,
                                  size: 18, color: Colors.greenAccent),
                            ),
                            title: Text(
                              task,
                              style: const TextStyle(
                                  color: Colors.white, fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(
                              m["time"]?.toString() ?? "",
                              style: const TextStyle(color: Colors.white70),
                            ),
                          );
                        }

                        // ✅ Else class timetable
                        return ListTile(
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.blueAccent.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.class_,
                                size: 18, color: Colors.blueAccent),
                          ),
                          title: Text(
                            m["subject"]?.toString() ?? "Unknown Subject",
                            style: const TextStyle(
                                color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            "${m["time"] ?? ""} • ${m["teacher"] ?? "No Teacher"}",
                            style: const TextStyle(color: Colors.white70),
                          ),
                        );
                      }).toList(),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF22C55E),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () => _save(context),
                icon: const Icon(Icons.save),
                label: const Text("Save to My Timetables"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}