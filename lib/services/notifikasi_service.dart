import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

class NotifikasiService {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _siap = false;

  static Future<void> _siapkan() async {
    if (_siap) return;
    tzdata.initializeTimeZones();
    final zona = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(zona.identifier));
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    _siap = true;
  }

  static Future<void> mintaIzin() async {
    await _siapkan();
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  static Future<void> jadwalkan(int jam, int menit) async {
    await _siapkan();
    final sekarang = tz.TZDateTime.now(tz.local);
    var waktu = tz.TZDateTime(tz.local, sekarang.year, sekarang.month,
        sekarang.day, jam, menit);
    if (!waktu.isAfter(sekarang)) {
      waktu = waktu.add(const Duration(days: 1));
    }
    await _plugin.zonedSchedule(
      id: 1,
      title: 'Kebiasaanku',
      body: 'Sudah cek kebiasaan hari ini?',
      scheduledDate: waktu,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'pengingat',
          'Pengingat harian',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  static Future<void> batalkan() async {
    await _siapkan();
    await _plugin.cancel(id: 1);
  }

  static Future<void> tampilkan({
    required int id,
    required String title,
    required String body,
  }) async {
    await _siapkan();
    await _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'pesan',
          'Notifikasi',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
    );
  }
}