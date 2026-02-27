import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../Services/timetable_service.dart';
import 'timetable_result_screen.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = TimetableService();
    final df = DateFormat("dd MMM yyyy, hh:mm a");

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        title: const Text("My Timetables"),
        backgroundColor: const Color(0xFF020617),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: service.streamTimetables(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text(
                "Error loading history",
                style: TextStyle(color: Colors.white70),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData) {
            return const Center(
              child: Text(
                "No data",
                style: TextStyle(color: Colors.white70),
              ),
            );
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(
              child: Text(
                "No saved timetables yet",
                style: TextStyle(color: Colors.white70),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final doc = docs[i];
              final data = doc.data();

              final title = (data["title"] ?? "Timetable").toString();
              final text = (data["timetableText"] ?? "").toString();
              final createdAt = data["createdAt"]?.toDate?.call();

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF111C33),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white12),
                ),
                child: ListTile(
                  title: Text(
                    title,
                    style: const TextStyle(color: Colors.white),
                  ),
                  subtitle: Text(
                    createdAt == null ? "Just now" : df.format(createdAt),
                    style: const TextStyle(color: Colors.white60),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.redAccent),
                    onPressed: () async {
                      await service.deleteTimetable(doc.id);

                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Deleted ✅")),
                      );
                    },
                  ),
                  onTap: () {
                    try {
                        final Map<String, dynamic> decoded = jsonDecode(text);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => TimetableResultScreen(
                              title: title,
                              timetableData: decoded,
                            ),
                          ),
                        );
                    } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text("Error parsing timetable: $e")),
                        );
                    }
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
