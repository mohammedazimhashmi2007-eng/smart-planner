import 'dart:convert';
import 'package:flutter/material.dart';

import '../Services/gemini_service.dart';
import 'timetable_result_screen.dart';

class ModulePreviewScreen extends StatelessWidget {
  final String moduleName;
  final Map<String, dynamic> data;

  const ModulePreviewScreen({
    super.key,
    required this.moduleName,
    required this.data,
  });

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
                children: data.entries.map((e) {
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
                onPressed: () async {
                  // ✅ Loading
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (_) =>
                    const Center(child: CircularProgressIndicator()),
                  );

                  try {
                    final ai = GeminiService();

                    // ✅ Prompt (simple but strict)
                    final prompt = """
You are an intelligent planner.

MODULE: $moduleName
USER INPUT JSON:
${jsonEncode(data)}

TASK:
Generate a weekly timetable based on the module and user input.
Return ONLY valid JSON. No markdown. No extra text.

OUTPUT FORMAT (EXACT):
{
  "title": "$moduleName",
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

                    // ✅ JSON Schema (forces correct structure)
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

                    // ✅ IMPORTANT: Use named parameters
                    final jsonText = await ai.generateJson(
                      prompt: prompt,
                      responseJsonSchema: schema,
                    );

                    // ✅ Parse JSON
                    final Map<String, dynamic> result =
                    jsonDecode(jsonText) as Map<String, dynamic>;

                    if (!context.mounted) return;

                    Navigator.pop(context); // close loading

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TimetableResultScreen(
                          title: moduleName,
                          timetableData: result,
                        ),
                      ),
                    );
                  } catch (e) {
                    if (context.mounted) {
                      Navigator.pop(context); // close loading
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Error: $e")),
                      );
                    }
                  }
                },
                child: const Text(
                  "Generate with Gemini",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}