import 'dart:convert';
import 'package:flutter/material.dart';
import '../Services/timetable_service.dart';
import '../Services/notification_service.dart';
import 'package:intl/intl.dart';

class TimetableResultScreen extends StatefulWidget {
  final Map<String, dynamic> timetableData;
  final String title;

  const TimetableResultScreen({
    super.key,
    required this.timetableData,
    required this.title,
  });

  @override
  State<TimetableResultScreen> createState() => _TimetableResultScreenState();
}

class _TimetableResultScreenState extends State<TimetableResultScreen> {
  final Set<int> _reminderIds = {};

  Future<void> _save(BuildContext context) async {
    try {
      final jsonString = jsonEncode(widget.timetableData);

      await TimetableService().saveTimetable(
        title: widget.title,
        timetableText: jsonString,
      );

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF16A34A),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          content: Row(
            children: const [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 10),
              Expanded(child: Text("Successfully saved to history!", style: TextStyle(fontWeight: FontWeight.bold))),
            ],
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Save failed: $e")),
      );
    }
  }

  Future<void> _toggleReminder(String day, Map<String, dynamic> item) async {
    final String subject = item["subject"]?.toString() ?? item["task"]?.toString() ?? "Activity";
    final String timeStr = item["time"]?.toString() ?? "";
    final int id = (day.hashCode + subject.hashCode + timeStr.hashCode).abs();

    if (_reminderIds.contains(id)) {
      await NotificationService().cancelNotification(id);
      setState(() => _reminderIds.remove(id));
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Reminder removed")));
    } else {
      final scheduledDate = _parseDateTime(day, timeStr);
      if (scheduledDate != null) {
        if (scheduledDate.isBefore(DateTime.now())) {
          if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Cannot set reminder for past time")));
          return;
        }

        await NotificationService().scheduleNotification(
          id: id,
          title: "Smart Planner: $subject",
          body: "Your scheduled activity starts now at $timeStr!",
          scheduledDate: scheduledDate,
        );
        setState(() => _reminderIds.add(id));
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Reminder set with sound! 🔔")));
      }
    }
  }

  DateTime? _parseDateTime(String dayName, String timeStr) {
    try {
      final now = DateTime.now();
      final days = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"];
      final targetDay = days.indexOf(dayName) + 1;
      
      int daysToAdd = targetDay - now.weekday;
      if (daysToAdd < 0) daysToAdd += 7;
      
      final date = now.add(Duration(days: daysToAdd));
      
      // Clean time string (e.g., "08:30 AM" or "8:30")
      final cleanTime = timeStr.replaceAll(RegExp(r'[^0-9: apmAPM]'), '').trim();
      final format = cleanTime.contains(RegExp(r'[aApP][mM]')) ? DateFormat("hh:mm a") : DateFormat("HH:mm");
      final time = format.parse(cleanTime);
      
      return DateTime(date.year, date.month, date.day, time.hour, time.minute);
    } catch (e) {
      debugPrint("Error parsing date: $e");
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final Map<String, dynamic> schedule =
        (widget.timetableData["timetable"] as Map?)?.cast<String, dynamic>() ??
            (widget.timetableData["days"] as Map?)?.cast<String, dynamic>() ??
            (widget.timetableData["schedule"] as Map?)?.cast<String, dynamic>() ??
            {};

    final days = schedule.keys.toList();

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        title: const Text("Your Smart Plan", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF020617),
        elevation: 0,
        actions: [
          IconButton(
            tooltip: "Save to History",
            onPressed: () => _save(context),
            icon: const Icon(Icons.bookmark_add_outlined, color: Colors.blueAccent),
          )
        ],
      ),
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: days.isEmpty ? _buildEmptyState() : _buildTimelineList(days, schedule),
          ),
          _buildBottomAction(context),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [const Color(0xFF3B82F6).withOpacity(0.2), const Color(0xFF1D4ED8).withOpacity(0.1)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.blueAccent.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome, color: Colors.amber, size: 20),
              const SizedBox(width: 8),
              Text(
                "AI GENERATED PLAN",
                style: TextStyle(color: Colors.blueAccent.shade100, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            widget.title,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 0.5),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineList(List<String> days, Map<String, dynamic> schedule) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: days.length,
      itemBuilder: (context, index) {
        final day = days[index];
        final items = (schedule[day] as List?) ?? [];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 8, top: 16, bottom: 12),
              child: Text(
                day.toUpperCase(),
                style: TextStyle(color: Colors.blueAccent.shade100, fontWeight: FontWeight.bold, letterSpacing: 1.5, fontSize: 14),
              ),
            ),
            ...items.map((item) => _buildScheduleItem(day, item)).toList(),
          ],
        );
      },
    );
  }

  Widget _buildScheduleItem(String day, dynamic raw) {
    final m = (raw as Map).cast<String, dynamic>();
    final time = m["time"]?.toString() ?? "--:--";
    final subject = m["subject"]?.toString() ?? m["task"]?.toString() ?? m["exercise"]?.toString() ?? m["activity"]?.toString() ?? "Activity";
    final teacher = m["teacher"]?.toString() ?? m["notes"]?.toString() ?? "";
    
    final int id = (day.hashCode + subject.hashCode + time.hashCode).abs();
    final bool isRemindEnabled = _reminderIds.contains(id);

    bool isBreak = subject.toLowerCase().contains("break") || subject.toLowerCase().contains("lunch");

    return IntrinsicHeight(
      child: Row(
        children: [
          Column(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: isBreak ? Colors.orangeAccent : Colors.blueAccent,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: (isBreak ? Colors.orangeAccent : Colors.blueAccent).withOpacity(0.4), blurRadius: 6, spreadRadius: 1)
                  ],
                ),
              ),
              Expanded(child: Container(width: 2, color: Colors.white10)),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF111C33),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isRemindEnabled ? Colors.blueAccent.withOpacity(0.5) : (isBreak ? Colors.orangeAccent.withOpacity(0.2) : Colors.white10)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(time, style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold, fontSize: 14)),
                            if (isBreak)
                              const Icon(Icons.coffee, color: Colors.orangeAccent, size: 16),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          subject,
                          style: TextStyle(
                            color: isBreak ? Colors.orangeAccent : Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (teacher.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            teacher,
                            style: const TextStyle(color: Colors.white54, fontSize: 13, fontStyle: FontStyle.italic),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (!isBreak) 
                    IconButton(
                      onPressed: () => _toggleReminder(day, m),
                      icon: Icon(
                        isRemindEnabled ? Icons.notifications_active : Icons.notifications_none,
                        color: isRemindEnabled ? Colors.blueAccent : Colors.white24,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.hourglass_empty, color: Colors.white24, size: 64),
          SizedBox(height: 16),
          Text("No schedule data found.", style: TextStyle(color: Colors.white30, fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildBottomAction(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF020617),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 20, offset: const Offset(0, -5))],
      ),
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          height: 55,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3B82F6),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 0,
            ),
            onPressed: () => _save(context),
            icon: const Icon(Icons.check_circle_outline),
            label: const Text("FINALIZE & SAVE", style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
          ),
        ),
      ),
    );
  }
}
