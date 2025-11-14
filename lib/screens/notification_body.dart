import 'package:flutter/material.dart';
import 'notification_manager.dart';

class NotificationBody extends StatefulWidget {
  const NotificationBody({super.key});

  @override
  State<NotificationBody> createState() => _NotificationBodyState();
}

class _NotificationBodyState extends State<NotificationBody> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),

      // 🗑️ ปุ่มลอย (ไอคอนถังขยะสีแดง พื้นหลังขาว)
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 80.0, right: 1.0),
        child: FloatingActionButton(
          backgroundColor: Colors.white,
          elevation: 5,
          tooltip: 'ล้างประวัติการแจ้งเตือน',
          onPressed: () async {
            if (NotificationManager().notifications.value.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('ไม่มีการแจ้งเตือนให้ล้าง'),
                  duration: Duration(seconds: 2),
                ),
              );
              return;
            }

            final confirm = await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                title: const Text(
                  'ล้างประวัติแจ้งเตือน',
                  style: TextStyle(
                    fontSize: 17, // ✅ ฟอนต์หัวเรื่องเล็กลง
                    fontWeight: FontWeight.w600,
                  ),
                ),
                content: const Text(
                  'คุณแน่ใจหรือไม่ว่าต้องการล้างประวัติการแจ้งเตือนทั้งหมด?',
                  style: TextStyle(
                    fontSize: 15, // ✅ ฟอนต์เนื้อหาลดลง
                    height: 1.3,
                  ),
                ),
                actions: [
                  TextButton(
                    child: const Text(
                      'ยกเลิก',
                      style: TextStyle(fontSize: 14),
                    ),
                    onPressed: () => Navigator.pop(context, false),
                  ),
                  TextButton(
                    child: const Text(
                      'ล้าง',
                      style: TextStyle(
                        color: Colors.redAccent,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    onPressed: () => Navigator.pop(context, true),
                  ),
                ],
              ),
            );

            if (confirm == true) {
              await NotificationManager().clearNotifications();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('🧹 ล้างประวัติการแจ้งเตือนแล้ว'),
                  duration: Duration(seconds: 2),
                  backgroundColor: Colors.redAccent,
                ),
              );
            }
          },
          child: const Icon(
            Icons.delete,
            color: Colors.redAccent,
            size: 30,
          ),
        ),
      ),

      body: ValueListenableBuilder<List<Map<String, String>>>(
        valueListenable: NotificationManager().notifications,
        builder: (context, notifications, _) {
          return Column(
            children: [
              // 🔵 Header
              Container(
                width: double.infinity,
                color: const Color(0xFF83CAF6),
                child: SafeArea(
                  bottom: false,
                  child: Container(
                    height: 80,
                    alignment: Alignment.bottomLeft,
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                    child: const Text(
                      'การแจ้งเตือน',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        height: 1.0,
                      ),
                    ),
                  ),
                ),
              ),

              // 🧾 Body
              Expanded(
                child: notifications.isEmpty
                    ? Center(
                        child: Text(
                          'ยังไม่มีการแจ้งเตือน',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: notifications.length,
                        itemBuilder: (context, index) {
                          final noti = notifications[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                color: Colors.white,
                                boxShadow: const [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 4,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(
                                    Icons.notifications_active,
                                    color: Colors.blueAccent,
                                    size: 22,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          noti["title"] ?? '',
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.black87,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        if (noti["message"] != null &&
                                            noti["message"]!.isNotEmpty)
                                          Text(
                                            noti["message"]!,
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: Colors.black87,
                                              height: 1.3,
                                            ),
                                          ),
                                        const SizedBox(height: 6),
                                        Text(
                                          noti["time"] ?? '',
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
