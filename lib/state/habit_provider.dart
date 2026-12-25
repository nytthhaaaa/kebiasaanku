import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:kebiasaanku/models/habit.dart';
import 'package:kebiasaanku/services/cloud_service.dart';
import 'package:kebiasaanku/storage/habit_db.dart';

class HabitProvider extends ChangeNotifier {
  String? _uid;
  HabitDb? _db;
  CloudService? _cloud;
  StreamSubscription? _langganan;
  List<Habit> _data = [];
  bool memuat = true;

  List<Habit> get data => List.unmodifiable(_data);

  Future<void> gantiAkun(String? uid) async {
    if (uid == _uid) return;
    _uid = uid;
    await Future.value(); // tunggu build selesai
    await _langganan?.cancel();
    _data = [];
    memuat = uid != null;
    notifyListeners();
    if (uid == null) return;

    final db = HabitDb(uid);
    final lokal = await db.semua(); // offline-first: SQLite dulu
    if (uid != _uid) return;
    _db = db;
    _cloud = CloudService(uid);
    _data = lokal;
    memuat = false;
    notifyListeners();

    _langganan = _cloud!.aliran().listen(
      (snap) async {
        // cache kosong belum tentu berarti datanya kosong
        if (snap.metadata.isFromCache && snap.docs.isEmpty) return;
        final baru = [
          for (final d in snap.docs)
            Habit.fromJson(d.data())..id = int.parse(d.id),
        ]..sort((a, b) => a.id!.compareTo(b.id!));
        await db.gantiSemua(baru);
        if (uid != _uid) return;
        _data = baru;
        notifyListeners();
      },
      onError: (e) => debugPrint('$e'),
    );
  }

  Future<void> tambah(Habit h) async {
    h.id = DateTime.now().microsecondsSinceEpoch;
    _data.add(h);
    notifyListeners();
    await _db!.tambah(h);
    _cloud!.simpan(h);
  }

  Future<void> perbarui(Habit lama, Habit baru) async {
    final i = _data.indexWhere((h) => h.id == lama.id);
    if (i == -1) return;
    baru.id = lama.id;
    _data[i] = baru;
    notifyListeners();
    await _db!.ubah(baru);
    _cloud!.simpan(baru);
  }

  Future<void> hapus(Habit h) async {
    _data.removeWhere((x) => x.id == h.id);
    notifyListeners();
    await _db!.hapus(h);
    _cloud!.hapus(h);
  }

  Future<void> tandai(Habit h) async {
    final k = kunci(hariIni());
    final selesai = !h.selesai.remove(k);
    if (selesai) h.selesai.add(k);
    notifyListeners();
    await _db!.catat(h, k, selesai);
    _cloud!.simpan(h);
  }

  @override
  void dispose() {
    _langganan?.cancel();
    super.dispose();
  }
}