import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:intl/intl.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;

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

    // -- FCM Minta izin notifikasi
    NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    debugPrint('FCM Status izin: ${settings.authorizationStatus}');

    // -- FCM Siapkan channel
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'high_importance_channel',
      'Notifikasi Penting',
      description: 'Channel untuk notifikasi pesanan realtime',
      importance: Importance.max,
    );
    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    // -- FCM Dengarkan notifikasi di foreground
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('FCM Foreground: ${message.notification?.title}');
      if (message.notification != null) {
        flutterLocalNotificationsPlugin.show(
          id: message.hashCode,
          title: message.notification!.title ?? "Notifikasi",
          body: message.notification!.body ?? "",
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
              'high_importance_channel',
              'Notifikasi Penting',
              importance: Importance.max,
              priority: Priority.high,
              showWhen: true,
            ),
          ),
        );
      }

      // -- Tangkap pesan rahasia (Data Payload) saat aplikasi terbuka
      if (message.data['action'] == 'new_schedule') {
        final title = message.data['title'] ?? 'Jadwal Puskesmas';
        final time = message.data['time'] ?? '08:00';
        
        int notifId = DateTime.now().millisecondsSinceEpoch ~/ 1000;
        scheduleReminder(
          notifId,
          "Waktunya: $title",
          "Sesuai jadwal Anda pada jam $time",
          time
        );
      }
    });
  }

  // Khusus inisialisasi di background agar tidak memicu dialog izin
  Future<void> initForBackground() async {
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);

    await flutterLocalNotificationsPlugin.initialize(
      settings: initializationSettings,
    );
  }

  // -- Ambil FCM Token perangkat ini
  Future<String?> getToken() async {
    final token = await _messaging.getToken();
    debugPrint('FCM Token: $token');
    return token;
  }

  // -- Daftarkan background handler
  static void registerBackgroundHandler(
      Future<void> Function(RemoteMessage) handler) {
    FirebaseMessaging.onBackgroundMessage(handler);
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
      DateTime time;
      try {
        // Coba baca format "08:00 AM"
        final DateFormat format = DateFormat("hh:mm a");
        time = format.parse(timeString);
      } catch (_) {
        // Jika gagal, baca format "08:00" (24 jam)
        final DateFormat format24 = DateFormat("HH:mm");
        time = format24.parse(timeString);
      }
      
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
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
      print("Alarm '$title' disetel untuk $scheduledDate");
    } catch (e) {
      print("Gagal menyetel alarm: $e");
    }
  }
}