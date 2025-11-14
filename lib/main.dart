import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:permission_handler/permission_handler.dart';  // ✅ ขอสิทธิ์ Android 13+
import 'screens/local_notification_service.dart'; // ✅ ใช้แจ้งเตือน Android
                

import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/sign_up_screen.dart';
import 'screens/main_screen.dart';
import 'screens/room_screen.dart';
import 'screens/control_screen.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ เริ่มต้นระบบแจ้งเตือน Android
  await LocalNotificationService.init();

  // ✅ ขอสิทธิ์การแจ้งเตือน (เฉพาะ Android 13+)
  await _requestNotificationPermission();

  // ✅ โหลด SharedPreferences ก่อนรันแอป
  final prefs = await SharedPreferences.getInstance();
  final bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;

  runApp(MyApp(isLoggedIn: isLoggedIn));
}

Future<void> _requestNotificationPermission() async {
  final status = await Permission.notification.status;
  if (!status.isGranted) {
    await Permission.notification.request();
  }
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;
  const MyApp({super.key, required this.isLoggedIn});

  final primaryColor = Colors.blueAccent;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Classroom Light Control',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: primaryColor,
        colorScheme: ColorScheme.fromSwatch(primarySwatch: Colors.blue)
            .copyWith(secondary: Colors.blueAccent),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(double.infinity, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ),

      // ✅ เปิดระบบหลายภาษา (ไทย/อังกฤษ)
      supportedLocales: const [
        Locale('en', 'US'),
        Locale('th', 'TH'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      locale: const Locale('th', 'TH'),

      // ✅ ถ้าเคยล็อกอิน → ไปหน้า MainScreen
      // ✅ ถ้ายังไม่เคย → ไปหน้า SplashScreen
      initialRoute: isLoggedIn ? '/floor' : '/', 
      routes: {
        '/': (context) => SplashScreen(),
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignUpScreen(),
        '/floor': (context) => const MainScreen(),
        '/room': (context) => RoomScreen(),
        '/control': (context) => ControlScreen(),
        
      },
    );
  }
}
