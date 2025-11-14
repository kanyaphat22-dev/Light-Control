import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationManager {
  static final NotificationManager _instance = NotificationManager._internal();
  factory NotificationManager() => _instance;
  NotificationManager._internal() {
    _loadFromPrefs();
  }

  // ใช้ ValueNotifier เพื่อให้ UI อัปเดตแบบเรียลไทม์
  ValueNotifier<List<Map<String, String>>> notifications = ValueNotifier([]);

  // โหลดข้อมูลจาก SharedPreferences
  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> saved = prefs.getStringList('notifications') ?? [];

    notifications.value = saved.map((e) {
      final parts = e.split('|');
      final title = parts[0];
      final message = parts.length > 2 ? parts[1] : '';
      final dt = DateTime.parse(parts.last).toLocal();
      final timeString =
          '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')} น.';
      return {'title': title, 'message': message, 'time': timeString};
    }).toList().reversed.toList();
  }

  // เพิ่มการแจ้งเตือนใหม่
  Future<void> addNotification(String title, String message) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> saved = prefs.getStringList('notifications') ?? [];
    saved.add('$title|$message|${DateTime.now().toIso8601String()}');
    await prefs.setStringList('notifications', saved);

    notifications.value = saved.map((e) {
      final parts = e.split('|');
      final title = parts[0];
      final message = parts.length > 2 ? parts[1] : '';
      final dt = DateTime.parse(parts.last).toLocal();
      final timeString =
          '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')} น.';
      return {'title': title, 'message': message, 'time': timeString};
    }).toList().reversed.toList();
  }

  // ✅ ฟังก์ชันล้างประวัติแจ้งเตือนทั้งหมด
  Future<void> clearNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('notifications');
    notifications.value = [];
  }
}
