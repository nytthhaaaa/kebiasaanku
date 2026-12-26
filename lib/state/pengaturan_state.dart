import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/notifikasi_service.dart';
import '../services/push_service.dart';

/// State halaman Pengaturan, disimpan di shared_preferences.
class PengaturanState extends ChangeNotifier {
  bool _temaGelap = false;
  bool _pengingatAktif = false;
  bool _pushAktif = false;
  TimeOfDay _jamPengingat = const TimeOfDay(hour: 7, minute: 0);

  bool get temaGelap => _temaGelap;
  bool get pengingatAktif => _pengingatAktif;
  bool get pushAktif => _pushAktif;
  TimeOfDay get jamPengingat => _jamPengingat;

  Future<void> muat() async {
    final prefs = await SharedPreferences.getInstance();
    _temaGelap = prefs.getBool('tema_gelap') ?? false;
    _pengingatAktif = prefs.getBool('pengingat_aktif') ?? false;
    _pushAktif = prefs.getBool('push_aktif') ?? false;
    _jamPengingat = TimeOfDay(
      hour: prefs.getInt('pengingat_jam') ?? 7,
      minute: prefs.getInt('pengingat_menit') ?? 0,
    );
    notifyListeners();
  }

  Future<void> ubahTema(bool nilai) async {
    _temaGelap = nilai;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('tema_gelap', nilai);
  }

  Future<void> ubahPengingat(bool nilai) async {
    _pengingatAktif = nilai;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('pengingat_aktif', nilai);
    if (nilai) {
      await NotifikasiService.mintaIzin();
      await NotifikasiService.jadwalkan(
        _jamPengingat.hour,
        _jamPengingat.minute,
      );
    } else {
      await NotifikasiService.batalkan();
    }
  }

  Future<void> ubahJam(TimeOfDay jam) async {
    _jamPengingat = jam;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('pengingat_jam', jam.hour);
    await prefs.setInt('pengingat_menit', jam.minute);
    if (_pengingatAktif) {
      await NotifikasiService.jadwalkan(jam.hour, jam.minute);
    }
  }

  Future<bool> ubahPush(bool nilai, String? uid) async {
    if (nilai) {
      final aktif = await PushService.instance.aktifkan(uid);
      if (!aktif) return false;
    } else {
      await PushService.instance.nonaktifkan();
    }

    _pushAktif = nilai;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('push_aktif', nilai);
    return true;
  }
}
