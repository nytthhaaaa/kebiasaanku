// Firebase Console and existing senders target FCM registration tokens.
// ignore_for_file: deprecated_member_use

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../firebase_options.dart';
import 'notifikasi_service.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  debugPrint('FCM message received in background: ${message.messageId}');
}

class PushService {
  PushService._();

  static final PushService instance = PushService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  StreamSubscription<RemoteMessage>? _pesanMasuk;
  StreamSubscription<RemoteMessage>? _pesanDibuka;
  StreamSubscription<String>? _tokenBerubah;
  String? _uid;
  String? _token;
  bool _aktif = false;
  bool _siap = false;

  Future<void> siapkan() async {
    if (_siap) return;
    final prefs = await SharedPreferences.getInstance();
    _aktif = prefs.getBool('push_aktif') ?? false;
    _token = prefs.getString('push_token');
    _pesanMasuk = FirebaseMessaging.onMessage.listen(
      (message) => _jalankan(_tampilkanPesan(message), 'show notification'),
      onError: (Object error) => debugPrint('FCM foreground error: $error'),
    );
    _pesanDibuka = FirebaseMessaging.onMessageOpenedApp.listen(
      _catatPesanDibuka,
      onError: (Object error) => debugPrint('FCM open error: $error'),
    );
    _tokenBerubah = _messaging.onTokenRefresh.listen(
      (token) => _jalankan(_simpanToken(token), 'save refreshed token'),
      onError: (Object error) => debugPrint('FCM token refresh error: $error'),
    );
    final pesanAwal = await _messaging.getInitialMessage();
    if (pesanAwal != null) _catatPesanDibuka(pesanAwal);
    _siap = true;
  }

  Future<bool> aktifkan(String? uid) async {
    if (uid == null) return false;
    final izin = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    if (izin.authorizationStatus != AuthorizationStatus.authorized &&
        izin.authorizationStatus != AuthorizationStatus.provisional) {
      return false;
    }

    _uid = uid;
    _aktif = true;
    final token = await _messaging.getToken();
    if (token == null) {
      _aktif = false;
      throw FirebaseException(
        plugin: 'firebase_messaging',
        message: 'FCM token is unavailable.',
      );
    }
    await _simpanToken(token);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('push_aktif', true);
    return true;
  }

  Future<void> nonaktifkan() async {
    final uid = _uid;
    final token = _token ?? await _messaging.getToken();
    if (uid != null && token != null) {
      await _hapusTokenAkun(uid, token);
    }
    await _messaging.deleteToken();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('push_aktif', false);
    await prefs.remove('push_token');
    _token = null;
    _aktif = false;
  }

  Future<void> ubahAkun(String? uid) async {
    if (uid == _uid) return;
    final akunLama = _uid;
    final tokenLama = _token;
    if (akunLama != null && tokenLama != null && _aktif) {
      await _hapusTokenAkun(akunLama, tokenLama);
    }
    _uid = uid;
    if (_aktif && uid != null) {
      final token = await _messaging.getToken();
      if (token != null) await _simpanToken(token);
    }
  }

  Future<void> _simpanToken(String token) async {
    final uid = _uid;
    if (!_aktif || uid == null) return;
    final prefs = await SharedPreferences.getInstance();
    final lama = _token ?? prefs.getString('push_token');
    final perangkat = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('devices');
    if (lama != null && lama != token) {
      await perangkat.doc(Uri.encodeComponent(lama)).delete();
    }
    await perangkat.doc(Uri.encodeComponent(token)).set({
      'token': token,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    _token = token;
    await prefs.setString('push_token', token);
  }

  Future<void> _hapusTokenAkun(String uid, String token) async {
    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('devices')
        .doc(Uri.encodeComponent(token))
        .delete();
  }

  Future<void> _tampilkanPesan(RemoteMessage message) async {
    final notifikasi = message.notification;
    if (notifikasi == null) return;
    await NotifikasiService.tampilkan(
      id: (message.messageId ?? '${message.hashCode}').hashCode & 0x7fffffff,
      title: notifikasi.title ?? 'Kebiasaanku',
      body: notifikasi.body ?? '',
    );
  }

  void _catatPesanDibuka(RemoteMessage message) {
    debugPrint('FCM notification opened: ${message.messageId}');
  }

  void _jalankan(Future<void> aksi, String konteks) {
    unawaited(
      aksi.then<void>(
        (_) {},
        onError: (Object error, StackTrace stackTrace) {
          debugPrint('FCM $konteks failed: $error');
        },
      ),
    );
  }

  Future<void> tutup() async {
    await _pesanMasuk?.cancel();
    await _pesanDibuka?.cancel();
    await _tokenBerubah?.cancel();
  }
}
