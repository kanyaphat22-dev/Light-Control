import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class LocalNotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    await _requestPermission();

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);

    await _plugin.initialize(initSettings);
    tz.initializeTimeZones();

    print("🔔 LocalNotificationService initialized successfully");
  }

  static Future<void> _requestPermission() async {
    final status = await Permission.notification.status;
    if (!status.isGranted) {
      final result = await Permission.notification.request();
      print(result.isGranted
          ? "✅ อนุญาตการแจ้งเตือนแล้ว"
          : "⚠️ ยังไม่ได้รับอนุญาตแจ้งเตือน");
    }
  }

  static Future<void> showInstantNotification(String title, String body) async {
    const androidDetails = AndroidNotificationDetails(
      'esp32_channel',
      'ESP32 Notifications',
      channelDescription: 'แจ้งเตือนจากระบบควบคุมไฟ',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      colorized: true,
      color: Color(0xFF2196F3), // ✅ ต้องใช้ได้หลัง import material.dart
      styleInformation: BigTextStyleInformation(''),
    );

    const details = NotificationDetails(android: androidDetails);

    await _plugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      details,
    );

    print("📢 แสดงแจ้งเตือนนอกแอป: $title");
  }
}
