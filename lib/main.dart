import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'providers/app_providers.dart';
import 'screens/splash_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/main_screen.dart';
import 'services/notification_service.dart';

// UBAH DI SINI: Tambahkan Future<void> dan async
Future<void> main() async { 
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null); 
  
  // -- INISIALISASI NOTIFIKASI --
  await NotificationService().init(); 
  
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