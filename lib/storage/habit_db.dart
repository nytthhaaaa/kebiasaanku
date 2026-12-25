import 'package:kebiasaanku/models/habit.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class HabitDb {
  final String uid; // tiap akun punya database sendiri
  HabitDb(this.uid);
  Database? _db;

  Future<Database> get db async => _db ??= await openDatabase(
        join(await getDatabasesPath(), 'kebiasaanku_$uid.db'),
        version: 1,
        onConfigure: (d) => d.execute('PRAGMA foreign_keys = ON'),
        onCreate: (d, v) async {
          await d.execute('''
            CREATE TABLE habits(
              id INTEGER PRIMARY KEY, nama TEXT, warna INTEGER,
              ikon INTEGER, target INTEGER, jam TEXT, hari TEXT, dibuat TEXT)
          ''');
          await d.execute('''
            CREATE TABLE catatan(
              habit_id INTEGER, tanggal TEXT, selesai INTEGER,
              PRIMARY KEY(habit_id, tanggal),
              FOREIGN KEY(habit_id) REFERENCES habits(id) ON DELETE CASCADE)
          ''');
        },
      );

  Map<String, Object?> _baris(Habit h) => {
        'id': h.id,
        'nama': h.nama,
        'warna': h.warna,
        'ikon': h.ikon,
        'target': h.target,
        'jam': h.jam,
        'hari': h.hari.join(','),
        'dibuat': h.dibuat.toIso8601String(),
      };

  Future<List<Habit>> semua() async {
    final d = await db;
    final hasil = <Habit>[];
    for (final r in await d.query('habits', orderBy: 'id')) {
      final catatan = await d.query(
        'catatan',
        where: 'habit_id = ? AND selesai = ?',
        whereArgs: [r['id'], 1],
      );
      hasil.add(Habit(
        nama: r['nama'] as String,
        warna: r['warna'] as int,
        ikon: r['ikon'] as int,
        target: r['target'] as int,
        jam: r['jam'] as String?,
        hari: (r['hari'] as String).split(',').map(int.parse).toSet(),
        dibuat: DateTime.parse(r['dibuat'] as String),
        selesai: {for (final c in catatan) c['tanggal'] as String},
      )..id = r['id'] as int);
    }
    return hasil;
  }

  Future<void> tambah(Habit h) async {
    await (await db).insert(
      'habits',
      _baris(h),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> ubah(Habit h) async {
    await (await db).update(
      'habits',
      _baris(h),
      where: 'id = ?',
      whereArgs: [h.id],
    );
  }

  Future<void> hapus(Habit h) async {
    await (await db).delete('habits', where: 'id = ?', whereArgs: [h.id]);
  }

  Future<void> catat(Habit h, String tanggal, bool selesai) async {
    await (await db).insert(
      'catatan',
      {'habit_id': h.id, 'tanggal': tanggal, 'selesai': selesai ? 1 : 0},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Menyamakan isi SQLite dengan data dari cloud.
  Future<void> gantiSemua(List<Habit> daftar) async {
    await (await db).transaction((t) async {
      await t.delete('habits');
      for (final h in daftar) {
        await t.insert('habits', _baris(h));
        for (final tanggal in h.selesai) {
          await t.insert(
            'catatan',
            {'habit_id': h.id, 'tanggal': tanggal, 'selesai': 1},
          );
        }
      }
    });
  }
}