import 'package:material_ui/material_ui.dart';
import 'package:kebiasaanku/models/habit.dart';

const daftarWarna = [
  Colors.teal,
  Colors.indigo,
  Colors.deepOrange,
  Colors.pink,
  Colors.green,
];

const daftarIkon = [
  Icons.star,
  Icons.fitness_center,
  Icons.menu_book,
  Icons.local_drink,
  Icons.bedtime,
  Icons.directions_run,
  Icons.restaurant,
  Icons.self_improvement,
];

class FormPage extends StatefulWidget {
  final Habit? habit;
  const FormPage({super.key, this.habit});

  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  final kunciForm = GlobalKey<FormState>();
  late final nama = TextEditingController(text: widget.habit?.nama);
  late int warna = widget.habit?.warna ?? 0;
  late int ikon = widget.habit?.ikon ?? 0;
  late int target = widget.habit?.target ?? 7;
  late String? jam = widget.habit?.jam;
  late Set<int> hari = {
    ...widget.habit?.hari ?? {1, 2, 3, 4, 5, 6, 7},
  };

  @override
  void dispose() {
    nama.dispose();
    super.dispose();
  }

  Future<void> pilihJam() async {
    final bagian = jam?.split(':');
    final pilihan = await showTimePicker(
      context: context,
      initialTime: bagian == null
          ? TimeOfDay.now()
          : TimeOfDay(
              hour: int.parse(bagian[0]),
              minute: int.parse(bagian[1]),
            ),
    );
    if (pilihan == null || !mounted) return;
    setState(
      () => jam =
          '${pilihan.hour.toString().padLeft(2, '0')}:'
          '${pilihan.minute.toString().padLeft(2, '0')}',
    );
  }

  void simpan() {
    if (!kunciForm.currentState!.validate()) return;
    if (hari.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Pilih minimal satu hari')));
      return;
    }
    Navigator.pop(
      context,
      Habit(
        nama: nama.text.trim(),
        warna: warna,
        ikon: ikon,
        target: target,
        jam: jam,
        hari: hari,
        selesai: widget.habit?.selesai,
        dibuat: widget.habit?.dibuat,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.habit == null ? 'Tambah kebiasaan' : 'Ubah kebiasaan',
        ),
      ),
      body: Form(
        key: kunciForm,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: nama,
              decoration: const InputDecoration(
                labelText: 'Nama kebiasaan',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Nama wajib diisi' : null,
            ),
            const SizedBox(height: 24),
            const Text('Ikon'),
            Wrap(
              spacing: 4,
              children: [
                for (var i = 0; i < daftarIkon.length; i++)
                  IconButton(
                    style: IconButton.styleFrom(
                      backgroundColor: ikon == i
                          ? daftarWarna[warna].shade100
                          : null,
                    ),
                    icon: Icon(daftarIkon[i], color: daftarWarna[warna]),
                    onPressed: () => setState(() => ikon = i),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            const Text('Warna'),
            Wrap(
              children: [
                for (var i = 0; i < daftarWarna.length; i++)
                  IconButton(
                    iconSize: 36,
                    color: daftarWarna[i],
                    icon: Icon(warna == i ? Icons.check_circle : Icons.circle),
                    onPressed: () => setState(() => warna = i),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            const Text('Jadwal hari'),
            Wrap(
              spacing: 8,
              children: [
                for (var d = 1; d <= 7; d++)
                  FilterChip(
                    label: Text(namaHari[d - 1]),
                    selected: hari.contains(d),
                    onSelected: (v) =>
                        setState(() => v ? hari.add(d) : hari.remove(d)),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<int>(
              initialValue: target,
              decoration: const InputDecoration(
                labelText: 'Target per minggu',
                border: OutlineInputBorder(),
              ),
              items: [
                for (var i = 1; i <= 7; i++)
                  DropdownMenuItem(value: i, child: Text('$i kali')),
              ],
              onChanged: (v) => setState(() => target = v ?? target),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.alarm),
              title: const Text('Jam pengingat'),
              subtitle: Text(jam ?? 'Tidak diatur'),
              onTap: pilihJam,
              trailing: jam == null
                  ? null
                  : IconButton(
                      tooltip: 'Hapus jam',
                      icon: const Icon(Icons.close),
                      onPressed: () => setState(() => jam = null),
                    ),
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: simpan, child: const Text('Simpan')),
          ],
        ),
      ),
    );
  }
}
