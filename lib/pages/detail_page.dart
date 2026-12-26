import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kebiasaanku/services/cloud_service.dart';
import 'package:kebiasaanku/models/habit.dart';
import 'package:kebiasaanku/pages/form_page.dart';
import 'package:kebiasaanku/state/habit_provider.dart';
import 'package:provider/provider.dart';

class DetailPage extends StatefulWidget {
  const DetailPage({super.key, required this.habit});

  final Habit habit;

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  Stream<DocumentSnapshot<Map<String, dynamic>>>? _aliran;

  @override
  void initState() {
    super.initState();
    // Pada pengujian, Firebase tidak diinisialisasi.
    if (Firebase.apps.isEmpty) return;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final id = widget.habit.id;
    if (uid != null && id != null) {
      _aliran = CloudService(uid).aliranSatu(id);
    }
  }

  Habit _habitTerbaru(HabitProvider provider) {
    for (final habit in provider.data) {
      if (habit.id == widget.habit.id) return habit;
    }
    return widget.habit;
  }

  Future<void> ubah() async {
    final provider = context.read<HabitProvider>();
    final habit = _habitTerbaru(provider);
    final baru = await Navigator.push<Habit>(
      context,
      MaterialPageRoute(builder: (_) => FormPage(habit: habit)),
    );
    if (baru == null || !mounted) return;
    provider.perbarui(habit, baru);
  }

  Future<void> hapus() async {
    final provider = context.read<HabitProvider>();
    final habit = _habitTerbaru(provider);
    final yakin = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Hapus "${habit.nama}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (yakin != true || !mounted) return;
    Navigator.pop(context);
    provider.hapus(habit);
  }

  Widget info(IconData ikon, String judul, String isi) {
    return Card(
      child: ListTile(
        leading: Icon(ikon),
        title: Text(judul),
        subtitle: Text(isi),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HabitProvider>();
    final habit = _habitTerbaru(provider);
    final warna = daftarWarna[habit.warna];
    final sekarang = hariIni();
    final aktif = habit.dijadwalkan(sekarang);
    final selesai = habit.sudah(sekarang);
    final kemajuan = habit.target > 0
        ? (habit.selesaiMingguIni / habit.target).clamp(0.0, 1.0)
        : 0.0;
    final jadwal = (habit.hari.toList()..sort())
        .map((h) => namaHari[h - 1])
        .join(', ');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Kebiasaan'),
        actions: [
          IconButton(
            tooltip: 'Ubah',
            icon: const Icon(Icons.edit),
            onPressed: ubah,
          ),
          IconButton(
            tooltip: 'Hapus',
            icon: const Icon(Icons.delete_outline),
            onPressed: hapus,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: warna,
            child: Icon(daftarIkon[habit.ikon], color: Colors.white, size: 40),
          ),
          const SizedBox(height: 12),
          Text(
            habit.nama,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          Text('Minggu ini: ${habit.selesaiMingguIni}/${habit.target}'),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: kemajuan,
            minHeight: 10,
            color: warna,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              for (var i = 6; i >= 0; i--)
                Expanded(
                  child: Tooltip(
                    message: _statusHari(habit, mundur(i)),
                    child: Column(
                      children: [
                        Text(namaHari[mundur(i).weekday - 1]),
                        Text('${mundur(i).day}'),
                        const SizedBox(height: 4),
                        Icon(
                          habit.sudah(mundur(i))
                              ? Icons.check_circle
                              : habit.dijadwalkan(mundur(i)) &&
                                    !mundur(i).isBefore(habit.dibuat)
                              ? Icons.radio_button_unchecked
                              : Icons.remove_circle_outline,
                          color: habit.sudah(mundur(i))
                              ? warna
                              : habit.dijadwalkan(mundur(i))
                              ? Colors.orange
                              : Colors.grey,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (_aliran != null)
            StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream: _aliran,
              builder: (context, snapshot) {
                final doc = snapshot.data;
                final status = snapshot.hasError
                    ? 'Gagal membaca data cloud'
                    : doc == null
                    ? 'Memuat...'
                    : doc.metadata.hasPendingWrites
                    ? 'Menunggu koneksi'
                    : doc.exists
                    ? 'Tersimpan di cloud'
                    : 'Belum ada di cloud';
                return info(Icons.cloud_done, 'Sinkronisasi', status);
              },
            ),
          info(Icons.local_fire_department, 'Streak', '${habit.streak}'),
          info(Icons.done_all, 'Total selesai', '${habit.selesai.length} hari'),
          info(Icons.calendar_month, 'Jadwal', jadwal),
          info(Icons.alarm, 'Jam pengingat', habit.jam ?? 'Tidak diatur'),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: aktif
                ? () => context.read<HabitProvider>().tandai(habit)
                : null,
            icon: Icon(selesai ? Icons.undo : Icons.check),
            label: Text(
              !aktif
                  ? 'Tidak dijadwalkan hari ini'
                  : selesai
                  ? 'Batalkan centang'
                  : 'Tandai selesai hari ini',
            ),
          ),
        ],
      ),
    );
  }

  String _statusHari(Habit habit, DateTime tanggal) {
    if (tanggal.isBefore(habit.dibuat)) return 'Belum mulai';
    if (!habit.dijadwalkan(tanggal)) return 'Hari libur';
    return habit.sudah(tanggal) ? 'Selesai' : 'Belum selesai';
  }
}