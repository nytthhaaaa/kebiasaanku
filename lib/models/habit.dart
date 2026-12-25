const namaHari = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

DateTime hariIni() {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day);
}

DateTime mundur(int i) {
  final t = hariIni();
  return DateTime(t.year, t.month, t.day - i);
}

String kunci(DateTime d) => '${d.year}-${d.month}-${d.day}';

class Habit {
  int? id;
  String nama;
  int warna;
  int ikon;
  int target; // berapa kali per minggu
  String? jam; // jam pengingat "HH:mm"
  Set<int> hari; // 1 = Senin ... 7 = Minggu
  Set<String> selesai;
  DateTime dibuat;

  Habit({
    required this.nama,
    required this.warna,
    this.ikon = 0,
    this.target = 7,
    this.jam,
    required this.hari,
    Set<String>? selesai,
    DateTime? dibuat,
  })  : selesai = selesai ?? {},
        dibuat = dibuat ?? hariIni();

  bool dijadwalkan(DateTime d) => hari.contains(d.weekday);
  bool sudah(DateTime d) => selesai.contains(kunci(d));

  int get selesaiMingguIni {
    var total = 0;
    for (var i = 0; i < hariIni().weekday; i++) {
      if (sudah(mundur(i))) total++;
    }
    return total;
  }

  // Hari ini yang belum dicentang tidak memutus streak.
  int get streak {
    var total = 0;
    for (var i = 0; i < 3650; i++) {
      final d = mundur(i);
      if (d.isBefore(dibuat)) break;
      if (!dijadwalkan(d)) continue;
      if (sudah(d)) {
        total++;
      } else if (i > 0) {
        break;
      }
    }
    return total;
  }

  Map<String, dynamic> toJson() => {
        'nama': nama,
        'warna': warna,
        'ikon': ikon,
        'target': target,
        'jam': jam,
        'hari': hari.toList(),
        'selesai': selesai.toList(),
        'dibuat': dibuat.toIso8601String(),
      };

  factory Habit.fromJson(Map<String, dynamic> j) => Habit(
        nama: j['nama'],
        warna: j['warna'],
        ikon: j['ikon'] ?? 0,
        target: j['target'] ?? 7,
        jam: j['jam'],
        hari: Set<int>.from(j['hari']),
        selesai: Set<String>.from(j['selesai']),
        dibuat: DateTime.parse(j['dibuat']),
      );
}