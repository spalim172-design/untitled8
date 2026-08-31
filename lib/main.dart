import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart'; // <--- Firebase Messaging
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'firebase_options.dart';
import 'login_page.dart';
import 'main_navigation_page.dart';

/// Firebase Background Message Handler
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
}

/// Global Theme Controller
final ValueNotifier<ThemeMode> themeModeNotifier =
    ValueNotifier<ThemeMode>(ThemeMode.dark);

/// Global Language Controller
/// true = Bangla
/// false = English
final ValueNotifier<bool> banglaNotifier = ValueNotifier<bool>(true);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ১. Initialize Firebase first
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    // Background messaging handler registration
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  } catch (e) {
    debugPrint("Firebase init error: $e");
  }

  // ২. AdMob SDK ইনিশিয়ালাইজ করা
  try {
    await MobileAds.instance.initialize();
  } catch (e) {
    debugPrint("AdMob init error: $e");
  }

  // ৩. সেভ থাকা সেটিংস (Theme & Language) লোড করা
  try {
    final prefs = await SharedPreferences.getInstance();

    // থিম লোড
    final isDark = prefs.getBool('isDark') ?? true;
    themeModeNotifier.value = isDark ? ThemeMode.dark : ThemeMode.light;

    // ভাষা লোড
    final isBangla = prefs.getBool('isBangla') ?? true;
    banglaNotifier.value = isBangla;
  } catch (e) {
    debugPrint("Preferences load error: $e");
  }

  // ৪. Load .env
  try {
    await dotenv.load(fileName: ".env");
  } catch (e) {
    debugPrint("Dotenv load error: $e");
  }

  runApp(const PurrPopAI());
}

class PurrPopAI extends StatelessWidget {
  const PurrPopAI({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeModeNotifier,
      builder: (context, themeMode, child) {
        return ValueListenableBuilder<bool>(
          valueListenable: banglaNotifier,
          builder: (context, isBangla, child) {
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              title: "PurrPop AI",

              // Theme
              themeMode: themeMode,

              // Light Theme
              theme: _lightTheme(),

              // Dark Theme
              darkTheme: _darkTheme(),

              // Language
              locale: Locale(isBangla ? "bn" : "en"),

              home: const LoginPage(),
            );
          },
        );
      },
    );
  }

  /// Light Theme
  ThemeData _lightTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: const Color(0xFFF5F7FB),
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.deepPurple,
        brightness: Brightness.light,
      ),
      textTheme: GoogleFonts.poppinsTextTheme(
        ThemeData.light().textTheme,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.deepPurple,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 55),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
    );
  }

  /// Dark Theme
  ThemeData _darkTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF0F172A),
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.deepPurple,
        brightness: Brightness.dark,
      ),
      textTheme: GoogleFonts.poppinsTextTheme(
        ThemeData.dark().textTheme,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.deepPurple,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 55),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
    );
  }
}
