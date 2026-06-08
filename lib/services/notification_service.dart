import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:intl/intl.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    // Inisialisasi zona waktu untuk alarm
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Jakarta')); // Waktu WIB

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);

    await flutterLocalNotificationsPlugin.initialize(
      settings: initializationSettings,
    );

    // Minta izin notifikasi (wajib untuk Android 13+)
    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  // Fungsi untuk trigger notifikasi tertunda (Keperluan laporan background/popup)
  Future<void> showImmediateNotification(String title, String body) async {
    // Jeda 5 detik agar Anda punya waktu untuk tekan tombol Home / minimize aplikasi
    await Future.delayed(const Duration(seconds: 5));

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: AndroidNotificationDetails(
        'momaid_channel_id',
        'Pengingat Momaid',
        channelDescription: 'Alarm untuk pengingat ibu hamil',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
      ),
    );
    await flutterLocalNotificationsPlugin.show(
      id: DateTime.now().millisecond,
      title: title,
      body: body,
      notificationDetails: platformChannelSpecifics,
    );
  }

  // Fungsi untuk menjadwalkan alarm
  Future<void> scheduleReminder(int id, String title, String body, String timeString) async {
    try {
      // Ubah format "08:00 AM" menjadi DateTime yang bisa dibaca sistem
      final DateFormat format = DateFormat("hh:mm a");
      final DateTime time = format.parse(timeString);
      
      final now = DateTime.now();
      var scheduledDate = DateTime(now.year, now.month, now.day, time.hour, time.minute);

      // Jika jam alarm sudah lewat hari ini, jadwalkan untuk besok
      if (scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }

      await flutterLocalNotificationsPlugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: tz.TZDateTime.from(scheduledDate, tz.local),
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'momaid_channel_id',
            'Pengingat Momaid',
            channelDescription: 'Alarm untuk pengingat ibu hamil',
            importance: Importance.max,
            priority: Priority.high,
            playSound: true,
            enableVibration: true,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
      print("Alarm '$title' disetel untuk $scheduledDate");
    } catch (e) {
      print("Gagal menyetel alarm: $e");
    }
  }
}