import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'module_preview_screen.dart';

class ModuleAcademicForm extends StatefulWidget {
  const ModuleAcademicForm({super.key});

  @override
  State<ModuleAcademicForm> createState() => _ModuleAcademicFormState();
}

class _ModuleAcademicFormState extends State<ModuleAcademicForm> {
  final _days = TextEditingController(text: "6");
  final _periods = TextEditingController(text: "8");
  final _periodDuration = TextEditingController(text: "45");
  final _breakAfter = TextEditingController(text: "2");
  final _breakDuration = TextEditingController(text: "15");
  final _lunchAfter = TextEditingController(text: "4");
  final _lunchDuration = TextEditingController(text: "45");
  final _startTime = TextEditingController(text: "08:30 AM");
  final _constraints = TextEditingController();

  final List<Map<String, String>> _subjectTeachers = [];
  final _subCtrl = TextEditingController();
  final _teachCtrl = TextEditingController();

  final List<Map<String, String>> _labs = [];
  final _labSubCtrl = TextEditingController();
  final _labTeachCtrl = TextEditingController();
  final _labPeriodsCtrl = TextEditingController(text: "2");

  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  bool _isAddingSubject = false;
  bool _isAddingLab = false;

  void _snack(String msg, {bool ok = true}) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: ok ? const Color(0xFF22C55E) : Colors.redAccent,
      ),
    );
  }

  Future<void> _syncToGlobal(String name, String type) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final collection = type == "subject" ? "subjects" : "teachers";
    final colRef = _db.collection("users").doc(user.uid).collection(collection);

    final existing = await colRef.where("name", isEqualTo: name).get();
    if (existing.docs.isEmpty) {
      await colRef.add({
        "name": name,
        "createdAt": FieldValue.serverTimestamp(),
      });
    }
  }

  Future<void> _addSubject() async {
    if (_isAddingSubject) return;
    if (_subCtrl.text.isEmpty || _teachCtrl.text.isEmpty) {
      _snack("Please enter both subject and teacher", ok: false);
      return;
    }

    setState(() => _isAddingSubject = true);

    try {
      final subject = _subCtrl.text.trim();
      final teacher = _teachCtrl.text.trim();

      await _syncToGlobal(subject, "subject");
      await _syncToGlobal(teacher, "teacher");

      if (!mounted) return;
      setState(() {
        _subjectTeachers.add({
          "subject": subject,
          "teacher": teacher,
        });
        _subCtrl.clear();
        _teachCtrl.clear();
      });
      _snack("Subject added ✅");
    } finally {
      if (mounted) setState(() => _isAddingSubject = false);
    }
  }

  Future<void> _addLab() async {
    if (_isAddingLab) return;
    if (_labSubCtrl.text.isEmpty || _labTeachCtrl.text.isEmpty) {
      _snack("Please enter both lab and teacher", ok: false);
      return;
    }

    setState(() => _isAddingLab = true);

    try {
      final lab = _labSubCtrl.text.trim();
      final teacher = _labTeachCtrl.text.trim();

      await _syncToGlobal(lab, "subject");
      await _syncToGlobal(teacher, "teacher");

      if (!mounted) return;
      setState(() {
        _labs.add({
          "subject": lab,
          "teacher": teacher,
          "periods": _labPeriodsCtrl.text.trim(),
        });
        _labSubCtrl.clear();
        _labTeachCtrl.clear();
        _labPeriodsCtrl.text = "2";
      });
      _snack("Lab added ✅");
    } finally {
      if (mounted) setState(() => _isAddingLab = false);
    }
  }

  @override
  void dispose() {
    _days.dispose();
    _periods.dispose();
    _periodDuration.dispose();
    _breakAfter.dispose();
    _breakDuration.dispose();
    _lunchAfter.dispose();
    _lunchDuration.dispose();
    _startTime.dispose();
    _constraints.dispose();
    _subCtrl.dispose();
    _teachCtrl.dispose();
    _labSubCtrl.dispose();
    _labTeachCtrl.dispose();
    _labPeriodsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        title: const Text("Academic Setup"),
        backgroundColor: const Color(0xFF020617),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionTitle("Time Configuration"),
            Row(
              children: [
                Expanded(child: _field("Days/Week", _days, icon: Icons.calendar_today)),
                const SizedBox(width: 12),
                Expanded(child: _field("Periods/Day", _periods, icon: Icons.format_list_numbered)),
              ],
            ),
            Row(
              children: [
                Expanded(child: _field("Start Time", _startTime, icon: Icons.start)),
                const SizedBox(width: 12),
                Expanded(child: _field("Duration (min)", _periodDuration, icon: Icons.timer)),
              ],
            ),
            
            const SizedBox(height: 10),
            _sectionTitle("Breaks & Lunch"),
            Row(
              children: [
                Expanded(child: _field("Short Break After", _breakAfter, icon: Icons.coffee, hint: "Period #")),
                const SizedBox(width: 12),
                Expanded(child: _field("Break Min", _breakDuration, icon: Icons.hourglass_empty)),
              ],
            ),
            Row(
              children: [
                Expanded(child: _field("Lunch After", _lunchAfter, icon: Icons.restaurant, hint: "Period #")),
                const SizedBox(width: 12),
                Expanded(child: _field("Lunch Min", _lunchDuration, icon: Icons.flatware)),
              ],
            ),

            const SizedBox(height: 10),
            _sectionTitle("Subjects & Teachers"),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF111C33),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white12),
              ),
              child: Column(
                children: [
                  TextField(
                    controller: _subCtrl,
                    style: const TextStyle(color: Colors.white),
                    decoration: _inputDec("Subject Name", Icons.book),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _teachCtrl,
                    style: const TextStyle(color: Colors.white),
                    decoration: _inputDec("Teacher Name", Icons.person),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent),
                      onPressed: _isAddingSubject ? null : _addSubject,
                      icon: _isAddingSubject 
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Icon(Icons.add, color: Colors.white),
                      label: const Text("ADD SUBJECT", style: TextStyle(color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),

            if (_subjectTeachers.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _subjectTeachers.map((item) => Chip(
                  backgroundColor: const Color(0xFF1E293B),
                  side: const BorderSide(color: Colors.blueAccent),
                  label: Text("${item['subject']} (${item['teacher']})", style: const TextStyle(color: Colors.white, fontSize: 12)),
                  onDeleted: () => setState(() => _subjectTeachers.remove(item)),
                  deleteIconColor: Colors.redAccent,
                )).toList(),
              ),
            ],

            const SizedBox(height: 20),
            _sectionTitle("Labs (Continuous Periods)"),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF111C33),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white12),
              ),
              child: Column(
                children: [
                  TextField(
                    controller: _labSubCtrl,
                    style: const TextStyle(color: Colors.white),
                    decoration: _inputDec("Lab Name", Icons.science),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: _labTeachCtrl,
                          style: const TextStyle(color: Colors.white),
                          decoration: _inputDec("Teacher", Icons.person),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 1,
                        child: TextField(
                          controller: _labPeriodsCtrl,
                          style: const TextStyle(color: Colors.white),
                          keyboardType: TextInputType.number,
                          decoration: _inputDec("Periods", Icons.repeat),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.indigoAccent),
                      onPressed: _isAddingLab ? null : _addLab,
                      icon: _isAddingLab
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Icon(Icons.science, color: Colors.white),
                      label: const Text("ADD LAB", style: TextStyle(color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),

            if (_labs.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _labs.map((item) => Chip(
                  backgroundColor: const Color(0xFF1E293B),
                  side: const BorderSide(color: Colors.indigoAccent),
                  label: Text("${item['subject']} (${item['teacher']}) - ${item['periods']} Periods", style: const TextStyle(color: Colors.white, fontSize: 12)),
                  onDeleted: () => setState(() => _labs.remove(item)),
                  deleteIconColor: Colors.redAccent,
                )).toList(),
              ),
            ],

            const SizedBox(height: 20),
            _sectionTitle("Special Constraints"),
            TextField(
              controller: _constraints,
              maxLines: 3,
              style: const TextStyle(color: Colors.white),
              decoration: _inputDec("e.g. Max 2 Math periods per day, No Physics on Monday...", Icons.rule),
            ),

            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 8,
                ),
                onPressed: () {
                  if (_subjectTeachers.isEmpty && _labs.isEmpty) {
                    ScaffoldMessenger.of(context).clearSnackBars();
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please add at least one subject or lab")));
                    return;
                  }
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ModulePreviewScreen(
                        moduleName: "Academic Class Timetable",
                        data: {
                          "Days per Week": _days.text,
                          "Periods per Day": _periods.text,
                          "Start Time": _startTime.text,
                          "Period Duration": "${_periodDuration.text} min",
                          "Short Break": "After Period ${_breakAfter.text} (${_breakDuration.text} min)",
                          "Lunch Break": "After Period ${_lunchAfter.text} (${_lunchDuration.text} min)",
                          "Subject-Teacher Mapping": _subjectTeachers.map((e) => "${e['subject']}: ${e['teacher']}").join(", "),
                          "Labs": _labs.map((e) => "${e['subject']} (${e['teacher']}) - ${e['periods']} cont. periods").join(", "),
                          "Constraints": _constraints.text,
                        },
                      ),
                    ),
                  );
                },
                child: const Text("GENERATE TIMETABLE", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String t) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Text(t, style: const TextStyle(color: Colors.blueAccent, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.1)),
  );

  Widget _field(String label, TextEditingController c, {required IconData icon, String? hint}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: c,
        style: const TextStyle(color: Colors.white, fontSize: 14),
        decoration: _inputDec(label, icon, hint: hint),
      ),
    );
  }

  InputDecoration _inputDec(String label, IconData icon, {String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white24, fontSize: 13),
      labelStyle: const TextStyle(color: Colors.white60, fontSize: 13),
      prefixIcon: Icon(icon, color: Colors.blueAccent, size: 20),
      filled: true,
      fillColor: const Color(0xFF111C33),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.blueAccent, width: 1)),
    );
  }
}
