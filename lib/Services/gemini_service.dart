import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class GeminiService {
  // ✅ This model is shown in official Gemini API docs for generateContent
  // You can change later if needed.
  static const String _model = "gemini-3-flash-preview";

  String _apiKey() {
    final apiKey = dotenv.env["GEMINI_API_KEY"];
    if (apiKey == null || apiKey.trim().isEmpty) {
      throw Exception("GEMINI_API_KEY missing in .env");
    }
    return apiKey.trim();
  }

  Uri _uri() => Uri.parse(
    "https://generativelanguage.googleapis.com/v1beta/models/$_model:generateContent",
  );

  // ✅ NEW: Plain text generation (for places where you don't need JSON)
  Future<String> generateText({required String prompt}) async {
    final res = await http.post(
      _uri(),
      headers: {
        "Content-Type": "application/json",
        "x-goog-api-key": _apiKey(),
      },
      body: jsonEncode({
        "contents": [
          {
            "parts": [
              {"text": prompt}
            ]
          }
        ],
        "generationConfig": {
          "temperature": 0.5,
        }
      }),
    );

    if (res.statusCode != 200) {
      throw Exception("Gemini Error ${res.statusCode}: ${res.body}");
    }

    final decoded = jsonDecode(res.body);
    final text = decoded["candidates"]?[0]?["content"]?["parts"]?[0]?["text"];
    if (text == null) {
      debugPrint("Gemini raw response: ${res.body}");
      throw Exception("Gemini returned empty text");
    }
    return text.toString();
  }

  // ✅ JSON generation (schema is OPTIONAL now)
  Future<String> generateJson({
    required String prompt,
    Map<String, dynamic>? responseJsonSchema,
  }) async {
    final generationConfig = <String, dynamic>{
      "responseMimeType": "application/json",
      "temperature": 0.4,
    };

    // Add schema only if provided
    if (responseJsonSchema != null) {
      generationConfig["responseJsonSchema"] = responseJsonSchema;
    }

    final body = {
      "contents": [
        {
          "parts": [
            {"text": prompt}
          ]
        }
      ],
      "generationConfig": generationConfig,
    };

    final res = await http.post(
      _uri(),
      headers: {
        "Content-Type": "application/json",
        "x-goog-api-key": _apiKey(),
      },
      body: jsonEncode(body),
    );

    if (res.statusCode != 200) {
      throw Exception("Gemini Error ${res.statusCode}: ${res.body}");
    }

    final decoded = jsonDecode(res.body);
    final text = decoded["candidates"]?[0]?["content"]?["parts"]?[0]?["text"];
    if (text == null) {
      debugPrint("Gemini raw response: ${res.body}");
      throw Exception("Gemini returned empty text");
    }

    return text.toString();
  }
}