import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kebiasaanku/firebase_options.dart';
import 'package:kebiasaanku/pages/splash_page.dart';
import 'package:kebiasaanku/services/push_service.dart';
import 'package:kebiasaanku/state/akun_provider.dart';
import 'package:kebiasaanku/state/habit_provider.dart';
import 'package:kebiasaanku/state/pengaturan_state.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  await PushService.instance.siapkan();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AkunProvider()),
        ChangeNotifierProxyProvider<AkunProvider, HabitProvider>(
          create: (_) => HabitProvider(),
          update: (_, akun, habit) => habit!..gantiAkun(akun.user?.uid),
        ),
        ChangeNotifierProvider(create: (_) => PengaturanState()..muat()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final temaGelap = context.watch<PengaturanState>().temaGelap;

    return MaterialApp(
      title: 'Kebiasaanku',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF7C4DFF),
        scaffoldBackgroundColor: const Color(0xFFF5F2FF),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorSchemeSeed: const Color(0xFF7C4DFF),
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      themeMode: temaGelap ? ThemeMode.dark : ThemeMode.light,
      home: const SplashPage(),
    );
  }
}