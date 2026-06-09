import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'providers/app_providers.dart';
import 'screens/splash_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/main_screen.dart';
import 'services/notification_service.dart';

// Handler untuk notifikasi yang diterima saat app di background/terminated
@pragma("vm:entry-point")
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print('Notifikasi diterima di background: ${message.messageId}');

  // Jika VPS mengirimkan data payload dengan action 'new_schedule'
  if (message.data['action'] == 'new_schedule') {
    final title = message.data['title'] ?? 'Jadwal Puskesmas';
    final time = message.data['time'] ?? '08:00';
    
    // Inisialisasi service untuk background
    await NotificationService().initForBackground();
    
    // Setel alarm lokal agar berbunyi di jam tersebut
    int notifId = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    await NotificationService().scheduleReminder(
      notifId,
      "Waktunya: $title",
      "Sesuai jadwal Anda pada jam $time",
      time
    );
  }
}

Future<void> main() async { 
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null); 
  
  await Firebase.initializeApp();
  
  // -- INISIALISASI NOTIFIKASI --
  await NotificationService().init(); 
  NotificationService.registerBackgroundHandler(_firebaseMessagingBackgroundHandler);
  
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  
  runApp(const MomaidApp());
}

class MomaidApp extends StatelessWidget {
  const MomaidApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => ReminderProvider()),
      ],
      child: MaterialApp(
        title: 'Momaid',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          fontFamily: 'Inter',
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF7B6CF6)),
          scaffoldBackgroundColor: Colors.white,
        ),
        initialRoute: '/splash',
        routes: {
          '/splash':      (_) => const SplashScreen(),
          '/onboarding':  (_) => const OnboardingScreen(),
          '/login':       (_) => const LoginScreen(),
          '/register':    (_) => const RegisterScreen(),
          '/home':        (_) => const MainScreen(),
        },
      ),
    );
  }
}