import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:kebiasaanku/state/akun_provider.dart';
import 'package:provider/provider.dart';

import '../state/pengaturan_state.dart';

class PengaturanPage extends StatefulWidget {
  const PengaturanPage({super.key, this.onKeluar});

  final Future<void> Function()? onKeluar;

  @override
  State<PengaturanPage> createState() => _PengaturanPageState();
}

class _PengaturanPageState extends State<PengaturanPage> {
  Future<void> _pilihJam(BuildContext context) async {
    final state = context.read<PengaturanState>();
    final jam = await showTimePicker(
      context: context,
      initialTime: state.jamPengingat,
    );
    if (jam != null) await state.ubahJam(jam);
  }

  Future<void> _ubahPush(
    BuildContext context,
    PengaturanState state,
    bool aktif,
    String? uid,
  ) async {
    try {
      final berhasil = await state.ubahPush(aktif, uid);
      if (!berhasil && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Izin notifikasi push tidak diberikan.')),
        );
      }
    } on FirebaseException catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengatur notifikasi: ${error.message ?? error.code}'),
        ),
      );
    } on PlatformException catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengatur notifikasi: ${error.message}')),
      );
    }
  }

  Future<void> _keluar() async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text('Anda perlu masuk kembali untuk membuka akun ini.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (yakin != true || !mounted) return;

    try {
      final aksiKeluar = widget.onKeluar ?? context.read<AkunProvider>().keluar;
      await aksiKeluar();
      if (mounted) Navigator.of(context).popUntil((route) => route.isFirst);
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal keluar: ${error.message ?? error.code}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<PengaturanState>();

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        children: [
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode),
            title: const Text('Tema gelap'),
            value: state.temaGelap,
            onChanged: context.read<PengaturanState>().ubahTema,
          ),
          SwitchListTile(
            secondary: const Icon(Icons.notifications),
            title: const Text('Pengingat harian'),
            value: state.pengingatAktif,
            onChanged: context.read<PengaturanState>().ubahPengingat,
          ),
          SwitchListTile(
            secondary: const Icon(Icons.notifications_active),
            title: const Text('Notifikasi push'),
            subtitle: const Text('Terima pemberitahuan dari aplikasi'),
            value: state.pushAktif,
            onChanged: (aktif) =>
                _ubahPush(
                  context,
                  state,
                  aktif,
                  context.read<AkunProvider>().user?.uid,
                ),
          ),
          ListTile(
            leading: const Icon(Icons.schedule),
            title: const Text('Jam pengingat'),
            subtitle: Text(state.jamPengingat.format(context)),
            enabled: state.pengingatAktif,
            onTap: () => _pilihJam(context),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Keluar'),
            onTap: _keluar,
          ),
        ],
      ),
    );
  }
}