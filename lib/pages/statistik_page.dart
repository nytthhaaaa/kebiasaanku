import 'package:material_ui/material_ui.dart';
import 'package:kebiasaanku/models/habit.dart';
import 'package:kebiasaanku/pages/form_page.dart';

class StatistikPage extends StatelessWidget {
  final List<Habit> data;
  const StatistikPage({super.key, required this.data});

  int streakTerbaik(Habit h) {
    var terbaik = 0;
    var sekarang = 0;
    var d = h.dibuat;
    while (!d.isAfter(hariIni())) {
      if (h.dijadwalkan(d)) {
        if (h.sudah(d)) {
          sekarang++;
          if (sekarang > terbaik) terbaik = sekarang;
        } else {
          sekarang = 0;
        }
      }
      d = DateTime(d.year, d.month, d.day + 1);
    }
    return terbaik;
  }

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const Center(child: Text('Belum ada data statistik'));
    }
    var total = 0;
    var terbaik = 0;
    for (final h in data) {
      total += h.selesai.length;
      final s = streakTerbaik(h);
      if (s > terbaik) terbaik = s;
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            angka(Icons.local_fire_department, '$terbaik', 'Streak terbaik'),
            const SizedBox(width: 12),
            angka(Icons.check_circle, '$total', 'Total selesai'),
          ],
        ),
        const SizedBox(height: 24),
        const Text('Selesai dalam 7 hari', style: TextStyle(fontSize: 18)),
        const SizedBox(height: 12),
        grafik(),
        const SizedBox(height: 12),
        for (final h in data) kartu(h),
      ],
    );
  }

  Widget angka(IconData ikon, String nilai, String label) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(ikon, color: Colors.deepOrange, size: 32),
              Text(nilai, style: const TextStyle(fontSize: 28)),
              Text(label),
            ],
          ),
        ),
      ),
    );
  }

  Widget grafik() {
    return SizedBox(
      height: 180,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [for (var i = 6; i >= 0; i--) batang(mundur(i))],
      ),
    );
  }

  Widget batang(DateTime d) {
    final jadwal = data
        .where((h) => !d.isBefore(h.dibuat) && h.dijadwalkan(d))
        .toList();
    final beres = jadwal.where((h) => h.sudah(d)).length;
    final nilai = jadwal.isEmpty ? 0.0 : beres / jadwal.length;

    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text('$beres'),
          Container(
            height: 4 + 120 * nilai,
            margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.teal,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          Text(namaHari[d.weekday - 1]),
        ],
      ),
    );
  }

  Widget kartu(Habit h) {
    var jadwal = 0;
    var beres = 0;
    for (var i = 0; i < 7; i++) {
      final d = mundur(i);
      if (d.isBefore(h.dibuat) || !h.dijadwalkan(d)) continue;
      jadwal++;
      if (h.sudah(d)) beres++;
    }
    final nilai = jadwal == 0 ? 0.0 : beres / jadwal;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${h.nama}: ${(nilai * 100).round()}% ($beres dari $jadwal)'),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: nilai,
            minHeight: 10,
            color: daftarWarna[h.warna],
          ),
        ],
      ),
    );
  }
}