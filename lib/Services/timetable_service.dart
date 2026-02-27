import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TimetableService {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  String get _uid {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw Exception("Not logged in");
    return uid;
  }

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection("users").doc(_uid).collection("timetables");

  // ✅ SAVE timetable
  Future<void> saveTimetable({
    required String title,
    required String timetableText,
  }) async {
    await _col.add({
      "title": title,
      "timetableText": timetableText,
      "createdAt": FieldValue.serverTimestamp(),
    });
  }

  // ✅ STREAM timetables (History Screen uses this)
  Stream<QuerySnapshot<Map<String, dynamic>>> streamTimetables() {
    return _col.orderBy("createdAt", descending: true).snapshots();
  }

  // ✅ DELETE timetable
  Future<void> deleteTimetable(String id) async {
    await _col.doc(id).delete();
  }

  // ✅ THIS IS THE METHOD SETTINGS SCREEN NEEDS
  Future<QuerySnapshot<Map<String, dynamic>>> fetchLatestTimetables({int limit = 20}) async {
    return _col
        .orderBy("createdAt", descending: true)
        .limit(limit)
        .get();
  }
}
