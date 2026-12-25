import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../services/push_service.dart';

class AkunProvider extends ChangeNotifier {
  final _auth = FirebaseAuth.instance;
  StreamSubscription<User?>? _langganan;
  User? user;
  bool proses = false;

  AkunProvider() {
    user = _auth.currentUser;
    unawaited(_ubahAkunPush(user?.uid));
    _langganan = _auth.authStateChanges().listen((u) {
      user = u;
      notifyListeners();
      unawaited(_ubahAkunPush(u?.uid));
    }, onError: (Object error) => debugPrint('Auth state error: $error'));
  }

  Future<void> _ubahAkunPush(String? uid) async {
    try {
      await PushService.instance.ubahAkun(uid);
    } on FirebaseException catch (error) {
      debugPrint('Failed to sync FCM token with account: ${error.message}');
    }
  }

  // Mengembalikan null kalau berhasil, atau pesan kesalahan.
  Future<String?> masuk(String email, String sandi) => _jalankan(
    () => _auth.signInWithEmailAndPassword(email: email, password: sandi),
  );

  Future<String?> daftar(String email, String sandi) => _jalankan(
    () => _auth.createUserWithEmailAndPassword(email: email, password: sandi),
  );

  Future<void> keluar() => _auth.signOut();

  @override
  void dispose() {
    _langganan?.cancel();
    super.dispose();
  }

  Future<String?> _jalankan(Future<UserCredential> Function() aksi) async {
    proses = true;
    notifyListeners();
    try {
      await aksi();
      return null;
    } on FirebaseAuthException catch (e) {
      return switch (e.code) {
        'email-already-in-use' => 'Email sudah terdaftar',
        'invalid-email' => 'Format email salah',
        'weak-password' => 'Kata sandi terlalu lemah',
        'invalid-credential' => 'Email atau kata sandi salah',
        'network-request-failed' => 'Tidak ada koneksi internet',
        _ => 'Gagal: ${e.code}',
      };
    } finally {
      proses = false;
      notifyListeners();
    }
  }
}
