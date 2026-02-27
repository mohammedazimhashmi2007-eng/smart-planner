import 'dart:convert';
import 'package:flutter/material.dart';

import '../Services/gemini_service.dart';
import 'timetable_result_screen.dart';

class ModulePreviewScreen extends StatefulWidget {
  final String moduleName;
  final Map<String, dynamic> data;

  const ModulePreviewScreen({
    super.key,
    required this.moduleName,
    required this.data,
  });

  @override
  State<ModulePreviewScreen> createState() => _ModulePreviewScreenState();
}

class _ModulePreviewScreenState extends State<ModulePreviewScreen> {
  bool _loading = false;

  void _snack(String msg, {bool ok = true}) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: ok ? const Color(0xFF22C55E) : Colors.redAccent,
      ),
    );
  }

  Future<void> _generate() async {
    if (_loading) return;

    setState(() => _loading = true);

    try {
      final ai = GeminiService();

      final prompt = """
You are an intelligent planner.

MODULE: ${widget.moduleName}
USER INPUT JSON:
${jsonEncode(widget.data)}

TASK:
Generate a weekly timetable based on the module and user input.
Return ONLY valid JSON. No markdown. No extra text.

OUTPUT FORMAT (EXACT):
{
  "title": "${widget.moduleName}",
  "timetable": {
    "Monday": [
      {"time":"09:00-10:00","subject":"Task","teacher":"Auto"}
    ],
    "Tuesday": [],
    "Wednesday": [],
    "Thursday": [],
    "Friday": [],
    "Saturday": [],
    "Sunday": []
  }
}

RULES:
- Always include "title" and "timetable".
- "timetable" keys must be day names (Monday..Sunday).
- Each day value is a list of objects.
- Each object must include "time", "subject", "teacher".
""";

      final schema = {
        "type": "object",
        "properties": {
          "title": {"type": "string"},
          "timetable": {
            "type": "object",
            "additionalProperties": {
              "type": "array",
              "items": {
                "type": "object",
                "properties": {
                  "time": {"type": "string"},
                  "subject": {"type": "string"},
                  "teacher": {"type": "string"},
                },
                "required": ["time", "subject", "teacher"]
              }
            }
          }
        },
        "required": ["title", "timetable"]
      };

      final jsonText = await ai.generateJson(
        prompt: prompt,
        responseJsonSchema: schema,
      );

      final Map<String, dynamic> result =
          jsonDecode(jsonText) as Map<String, dynamic>;

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => TimetableResultScreen(
            title: widget.moduleName,
            timetableData: result,
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        _snack("Error: $e", ok: false);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        title: const Text("Preview"),
        backgroundColor: const Color(0xFF020617),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: ListView(
                children: widget.data.entries.map((e) {
                  return ListTile(
                    title: Text(
                      e.key,
                      style: const TextStyle(color: Colors.white),
                    ),
                    subtitle: Text(
                      e.value.toString(),
                      style: const TextStyle(color: Colors.white70),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 12),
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
                onPressed: _loading ? null : _generate,
                child: _loading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        "GENERATE TIMETABLE",
                        style: TextStyle(
                            fontWeight: FontWeight.bold, color: Colors.white),
                      ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
