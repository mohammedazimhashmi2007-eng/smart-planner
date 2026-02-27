import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class OpenAIService {
  static const String _url = "https://api.openai.com/v1/chat/completions";

  /// Class timetable generator (structured inputs)
  Future<Map<String, dynamic>> generateTimetable({
    required String className,
    required List<String> days,
    required String startTime,
    required String endTime,
    required int periodMinutes,
    required int breakMinutes,
    required List<String> subjects,
    required List<String> teachers,
  }) async {
    final prompt = """
Create a smart weekly timetable in JSON format.

Class: $className
Days: ${days.join(", ")}
Time: $startTime to $endTime
Period: $periodMinutes minutes
Break: $breakMinutes minutes
Subjects: ${subjects.join(", ")}
Teachers: ${teachers.join(", ")}

Rules:
- Make day wise timetable
- Balance subjects
- Return strictly valid JSON. 
- Structure: { "className": "$className", "timetable": { "Monday": [ { "time": "10:00-11:00", "subject": "Math", "teacher": "Mr. A" } ] } }
""";

    final jsonString = await generateCustomPrompt(prompt);
    try {
        // Clean up markdown code blocks if present
        final cleanJson = jsonString.replaceAll("```json", "").replaceAll("```", "").trim();
        return jsonDecode(cleanJson);
    } catch (e) {
        throw Exception("Failed to parse AI response: $e");
    }
  }

  /// ✅ Custom prompt generator
  Future<String> generateCustomPrompt(String prompt) async {
    final apiKey = dotenv.env['OPENAI_API_KEY'];
    if (apiKey == null || apiKey.isEmpty) {
        throw Exception("API Key not found in .env");
    }

    final response = await http.post(
      Uri.parse(_url),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $apiKey",
      },
      body: jsonEncode({
        "model": "gpt-4o-mini", // Updated to latest mini model
        "messages": [
          {"role": "user", "content": prompt}
        ],
        "temperature": 0.7,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception("OpenAI Error: ${response.body}");
    }

    final data = jsonDecode(response.body);

    return data["choices"][0]["message"]["content"];
  }
}

