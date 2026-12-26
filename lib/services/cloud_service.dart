import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:kebiasaanku/models/habit.dart';

class CloudService {
  final String uid;
  CloudService(this.uid);

  CollectionReference<Map<String, dynamic>> get _habits => FirebaseFirestore
      .instance
      .collection('users')
      .doc(uid)
      .collection('habits');

  Stream<QuerySnapshot<Map<String, dynamic>>> aliran() => _habits.snapshots();

  Stream<DocumentSnapshot<Map<String, dynamic>>> aliranSatu(int id) =>
      _habits.doc('$id').snapshots(includeMetadataChanges: true);

  // Sengaja tidak ditunggu: saat offline, Firestore mengantre tulisan
  // dan mengirimnya otomatis setelah online.
  void simpan(Habit h) {
    _habits.doc('${h.id}').set(h.toJson()).catchError((e) => debugPrint('$e'));
  }

  void hapus(Habit h) {
    _habits.doc('${h.id}').delete().catchError((e) => debugPrint('$e'));
  }
}