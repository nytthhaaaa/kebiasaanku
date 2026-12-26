import 'package:material_ui/material_ui.dart';
import 'package:kebiasaanku/models/habit.dart';
import 'package:kebiasaanku/pages/detail_page.dart';
import 'package:kebiasaanku/pages/form_page.dart';
import 'package:kebiasaanku/pages/pengaturan_page.dart';
import 'package:kebiasaanku/pages/statistik_page.dart';
import 'package:kebiasaanku/state/habit_provider.dart';
import 'package:kebiasaanku/widgets/quote_card.dart';
import 'package:provider/provider.dart';

const namaBulan = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

// nama: [indeks ikon, indeks warna]
const contohKebiasaan = {
  'Minum air': [3, 1],
  'Olahraga': [1, 2],
  'Baca buku': [2, 4],
  'Tidur cukup': [4, 3],
};

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int tab = 0; // state lokal, hanya dipakai halaman ini

  HabitProvider get provider => context.read<HabitProvider>();
  List<Habit> get data => provider.data;

  Future<void> bukaForm([Habit? lama]) async {
    final baru = await Navigator.push<Habit>(
      context,
      MaterialPageRoute(builder: (_) => FormPage(habit: lama)),
    );
    if (baru == null || !mounted) return;
    if (lama == null) {
      provider.tambah(baru);
    } else {
      provider.perbarui(lama, baru);
    }
  }

  Future<void> hapus(Habit h) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Hapus "${h.nama}"?'),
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
    if (yakin == true && mounted) provider.hapus(h);
  }

  String get salam {
    final jam = DateTime.now().hour;
    if (jam < 11) return 'Selamat pagi';
    if (jam < 15) return 'Selamat siang';
    if (jam < 18) return 'Selamat sore';
    return 'Selamat malam';
  }

  bool tuntas(DateTime d) {
    final jadwal = data.where((h) => !d.isBefore(h.dibuat) && h.dijadwalkan(d));
    return jadwal.isNotEmpty && jadwal.every((h) => h.sudah(d));
  }

  Widget deretTanggal() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          for (var i = 6; i >= 0; i--) kotakTanggal(mundur(i), i == 0),
        ],
      ),
    );
  }

  Widget kotakTanggal(DateTime d, bool iniHari) {
    final warnaTeks = iniHari ? Colors.white : Colors.black87;
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 3),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: iniHari ? const Color(0xFF7C4DFF) : Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Text(
              namaHari[d.weekday - 1],
              style: TextStyle(color: warnaTeks, fontSize: 12),
            ),
            Text(
              '${d.day}',
              style: TextStyle(color: warnaTeks, fontWeight: FontWeight.bold),
            ),
            Icon(
              tuntas(d) ? Icons.star : Icons.circle,
              size: tuntas(d) ? 16 : 6,
              color: tuntas(d) ? Colors.amber : Colors.grey,
            ),
          ],
        ),
      ),
    );
  }

  Widget ringkasan() {
    final sekarang = hariIni();
    final jadwal = data.where((h) => h.dijadwalkan(sekarang)).toList();
    final beres = jadwal.where((h) => h.sudah(sekarang)).length;
    final nilai = jadwal.isEmpty ? 0.0 : beres / jadwal.length;

    return Container(
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF7C4DFF), Color(0xFF448AFF)],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  salam,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${namaHari[sekarang.weekday - 1]}, ${sekarang.day} '
                  '${namaBulan[sekarang.month - 1]} ${sekarang.year}',
                  style: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 12),
                Text(
                  jadwal.isEmpty
                      ? 'Tidak ada jadwal hari ini'
                      : '$beres dari ${jadwal.length} selesai',
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: nilai),
            duration: const Duration(milliseconds: 700),
            builder: (_, v, _) => Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 76,
                  height: 76,
                  child: CircularProgressIndicator(
                    value: v,
                    strokeWidth: 8,
                    color: Colors.white,
                    backgroundColor: Colors.white24,
                  ),
                ),
                Text(
                  '${(v * 100).round()}%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget kartu(Habit h) {
    final sekarang = hariIni();
    final warna = daftarWarna[h.warna];
    final aktif = h.dijadwalkan(sekarang);
    final selesai = h.sudah(sekarang);
    final streak = aktif
        ? 'Streak: ${h.streak}'
        : 'Libur hari ini, streak: ${h.streak}';

    return AnimatedContainer(
      key: ObjectKey(h),
      duration: const Duration(milliseconds: 400),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: selesai ? warna.shade100 : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: warna.shade200, width: 2),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: ListTile(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => DetailPage(habit: h)),
          ),
          leading: CircleAvatar(
            backgroundColor: warna,
            child: Icon(daftarIkon[h.ikon], color: Colors.white),
          ),
          title: Text(
            h.nama,
            style: TextStyle(
              color: Colors.black87,
              fontWeight: FontWeight.w600,
              decoration: selesai ? TextDecoration.lineThrough : null,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(streak, style: const TextStyle(color: Colors.black54)),
              Text(
                'Minggu ini: ${h.selesaiMingguIni}/${h.target}',
                style: const TextStyle(color: Colors.black54),
              ),
              if (h.jam != null)
                Row(
                  children: [
                    Icon(Icons.alarm, size: 16, color: warna),
                    const SizedBox(width: 4),
                    Text(h.jam!, style: const TextStyle(color: Colors.black54)),
                  ],
                ),
            ],
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: 'Hapus',
                icon: const Icon(Icons.delete_outline, color: Colors.black54),
                onPressed: () => hapus(h),
              ),
              IconButton(
                iconSize: 32,
                tooltip: 'Tandai selesai',
                onPressed: aktif ? () => provider.tandai(h) : null,
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder: (anak, animasi) =>
                      ScaleTransition(scale: animasi, child: anak),
                  child: Icon(
                    selesai ? Icons.check_circle : Icons.radio_button_unchecked,
                    key: ValueKey(selesai),
                    color: aktif ? warna : Colors.grey,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget contoh() {
    final belumAda = contohKebiasaan.entries
        .where((c) => !data.any((h) => h.nama == c.key))
        .toList();
    if (belumAda.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Tambah cepat'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final c in belumAda)
              ActionChip(
                avatar: Icon(daftarIkon[c.value[0]], size: 18),
                label: Text(c.key),
                onPressed: () => provider.tambah(
                  Habit(
                    nama: c.key,
                    ikon: c.value[0],
                    warna: c.value[1],
                    hari: {1, 2, 3, 4, 5, 6, 7},
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget daftar() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
      children: [
        deretTanggal(),
        ringkasan(),
        const KartuKutipan(),
        if (tuntas(hariIni()))
          Card(
            color: Colors.amber.shade100,
            margin: const EdgeInsets.only(bottom: 16),
            child: const ListTile(
              leading: Icon(Icons.emoji_events, color: Colors.orange, size: 36),
              title: Text(
                'Hebat! Semua selesai hari ini',
                style: TextStyle(color: Colors.black87),
              ),
            ),
          ),
        contoh(),
        if (data.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 32),
            child: Center(child: Text('Tekan + untuk menambah kebiasaan')),
          ),
        for (final h in data) kartu(h),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // watch: halaman dibangun ulang setiap provider berubah
    final state = context.watch<HabitProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kebiasaanku'),
        actions: [
          IconButton(
            tooltip: 'Pengaturan',
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PengaturanPage()),
            ),
          ),
          if (tab == 0)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: ClipOval(
                child: Image.asset('assets/logo.png', width: 40, height: 40),
              ),
            ),
        ],
      ),
      body: state.memuat
          ? const Center(child: CircularProgressIndicator())
          : tab == 0
          ? daftar()
          : Consumer<HabitProvider>(
              builder: (_, habit, _) => StatistikPage(data: habit.data),
            ),
      floatingActionButton: tab == 0 && !state.memuat
          ? FloatingActionButton(
              onPressed: () => bukaForm(),
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.today), label: 'Hari ini'),
          NavigationDestination(
            icon: Icon(Icons.bar_chart),
            label: 'Statistik',
          ),
        ],
      ),
    );
  }
}
