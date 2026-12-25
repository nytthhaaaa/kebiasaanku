import 'package:flutter_test/flutter_test.dart';
import 'package:kebiasaanku/models/habit.dart';

void main() {
  test('hariIni mengembalikan tanggal tanpa komponen waktu', () {
    final tanggal = hariIni();

    expect(tanggal.hour, 0);
    expect(tanggal.minute, 0);
    expect(tanggal.second, 0);
  });

  test('mundur menghasilkan tanggal beberapa hari sebelumnya', () {
    expect(mundur(3), hariIni().subtract(const Duration(days: 3)));
  });

  test('kunci membuat format tanggal konsisten', () {
    expect(kunci(DateTime(2026, 1, 2)), '2026-1-2');
  });

  test('jadwal hanya aktif pada hari yang dipilih', () {
    final habit = Habit(nama: 'Baca', warna: 0, hari: {1, 3});

    expect(habit.dijadwalkan(DateTime(2026, 1, 5)), isTrue);
    expect(habit.dijadwalkan(DateTime(2026, 1, 6)), isFalse);
  });

  test('sudah mengenali tanggal yang tercatat selesai', () {
    final tanggal = hariIni();
    final habit = Habit(
      nama: 'Baca',
      warna: 0,
      hari: {tanggal.weekday},
      selesai: {kunci(tanggal)},
    );

    expect(habit.sudah(tanggal), isTrue);
  });

  test('selesaiMingguIni menghitung penyelesaian sejak Senin', () {
    final sekarang = hariIni();
    final selesai = {
      for (var i = 0; i < sekarang.weekday; i++) kunci(mundur(i)),
    };
    final habit = Habit(
      nama: 'Baca',
      warna: 0,
      hari: {1, 2, 3, 4, 5, 6, 7},
      selesai: selesai,
    );

    expect(habit.selesaiMingguIni, sekarang.weekday);
  });

  test('hari ini yang belum dicentang tidak memutus streak', () {
    final kemarin = mundur(1);
    final habit = Habit(
      nama: 'Baca',
      warna: 0,
      hari: {1, 2, 3, 4, 5, 6, 7},
      selesai: {kunci(kemarin)},
      dibuat: mundur(7),
    );

    expect(habit.streak, 1);
  });

  test('hari terjadwal yang terlewat memutus streak', () {
    final habit = Habit(
      nama: 'Baca',
      warna: 0,
      hari: {1, 2, 3, 4, 5, 6, 7},
      selesai: {kunci(hariIni()), kunci(mundur(2))},
      dibuat: mundur(7),
    );

    expect(habit.streak, 1);
  });
}
