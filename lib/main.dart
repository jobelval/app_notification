import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

void main() {
  tz.initializeTimeZones();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'App_Notification',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const NotificationDemo(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class NotificationDemo extends StatefulWidget {
  const NotificationDemo({super.key});

  @override
  State<NotificationDemo> createState() => _NotificationDemoState();
}

class _NotificationDemoState extends State<NotificationDemo> {
  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  @override
  void initState() {
    super.initState();
    _initNotifications();
  }

  Future<void> _initNotifications() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    await _notifications
        .initialize(const InitializationSettings(android: android, iOS: ios));

    // ENPÒTAN: Mande pèmisyon pou Android 13+ (API 33+)
    await _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    // Mande pèmisyon pou pwograme notifikasyon egzak
    await _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestExactAlarmsPermission();
  }

  // 1. Notifikasyon imedya
  Future<void> _showImmediateNotification() async {
    print(' N Ap eseye voye notifikasyon konnya ');
    try {
      const android = AndroidNotificationDetails(
        'immediate_channel',
        'Notifikasyon Imedya',
        channelDescription: 'Notifikasyon an ap parèt tousuit san pran tan !!!',
        importance: Importance.high,
        priority: Priority.high,
      );
      await _notifications.show(
        0,
        'Notifikasyon parèt konnya ',
        'Sa a se yon notifikasyon ki parèt tousuit!',
        const NotificationDetails(
            android: android, iOS: DarwinNotificationDetails()),
      );
      print('Notifikasyon voye!');
    } catch (e) {
      print('❌ Erè: $e');
    }
  }

  // 2. Notifikasyon pwograme (5 segonn)
  Future<void> _showScheduledNotification() async {
    await _notifications.zonedSchedule(
      1,
      '⏰ Notifikasyon Pwograme',
      'Mesaj sa a te pwograme pou 5 segond !!!',
      tz.TZDateTime.now(tz.local).add(const Duration(seconds: 5)),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'scheduled_channel',
          'Notifikasyon Pwograme',
          channelDescription: 'Notifikasyon ki parèt apre yon tan',
          importance: Importance.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Notifikasyon ap parèt nan 5 segond !!!')),
    );
  }

  // 3. Notifikasyon ki repete (chak minit)
  Future<void> _showRepeatingNotification() async {
    const android = AndroidNotificationDetails(
      'repeating_channel',
      'Notifikasyon k ap Repete',
      channelDescription: 'Notifikasyon k ap repete chak minit',
      importance: Importance.high,
    );
    await _notifications.periodicallyShow(
      2,
      '🔁 Notifikasyon sa ap Repete',
      'Mesaj sa a ap repete chak yon minit',
      RepeatInterval.everyMinute,
      const NotificationDetails(
          android: android, iOS: DarwinNotificationDetails()),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Notifikasyon ap repete chak yon minit!')),
    );
  }

  // 4. Notifikasyon ak tèks long
  Future<void> _showBigTextNotification() async {
    const android = AndroidNotificationDetails(
      'bigtext_channel',
      'Tèks Long',
      channelDescription: 'Notifikasyon ak anpil tèks',
      importance: Importance.high,
      styleInformation: BigTextStyleInformation(
        'Sa a se yon notifikasyon ki gen anpil tèks. Li pèmèt ou montre enfòmasyon detaye '
        'ak plizyè liy. Itilizatè ka devlope notifikasyon an pou li tout kontni an. '
        'Trè itil pou mesaj long oswa detay enpòtan. 📝',
        htmlFormatBigText: true,
        contentTitle: '📄 Tèks Long',
        summaryText: 'Klike pou wè plis',
      ),
    );
    await _notifications.show(
      3,
      '📄 Notifikasyon Tèks Long',
      'Klike pou wè tout mesaj la...',
      const NotificationDetails(
          android: android, iOS: DarwinNotificationDetails()),
    );
  }

  // 5. Notifikasyon ak imaj
  Future<void> _showImageNotification() async {
    const android = AndroidNotificationDetails(
      'image_channel',
      'Notifikasyon ak Imaj',
      channelDescription: 'Notifikasyon sa genyen yon imaj',
      importance: Importance.high,
      styleInformation: BigPictureStyleInformation(
        DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
        contentTitle: '🖼️ Imaj Notifikasyon',
        summaryText: 'Gade imaj sa a!',
        largeIcon: DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
      ),
    );
    await _notifications.show(
      4,
      '🖼️ Notifikasyon ak Imaj',
      'Sa a genyen yon imaj anndan l !!!',
      const NotificationDetails(
          android: android, iOS: DarwinNotificationDetails()),
    );
  }

  // Kanselasyon tout notifikasyon ki repete
  Future<void> _cancelAll() async {
    await _notifications.cancelAll();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Tout notifikasyon yo anile')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('App_Notification',
            style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildButton(
              icon: Icons.notifications_active,
              title: 'Notifikasion Imedyat',
              subtitle: 'Parèt tousuit san pran tan ! ',
              onPressed: _showImmediateNotification,
            ),
            const SizedBox(height: 16),
            _buildButton(
              icon: Icons.schedule,
              title: 'Notifikasion Pwograme',
              subtitle: 'Pwograme pou 5 segond',
              onPressed: _showScheduledNotification,
            ),
            const SizedBox(height: 16),
            _buildButton(
              icon: Icons.repeat,
              title: 'Notifikation Repete',
              subtitle: 'Repete chak minit',
              onPressed: _showRepeatingNotification,
            ),
            const SizedBox(height: 16),
            _buildButton(
              icon: Icons.article,
              title: 'Notifikasion ak gran tèks',
              subtitle: 'Notifikasyon ak tèks long',
              onPressed: _showBigTextNotification,
            ),
            const SizedBox(height: 16),
            _buildButton(
              icon: Icons.image,
              title: 'Notifikasion ak Imaj',
              subtitle: 'Notifikasyon ki genyen imaj',
              onPressed: _showImageNotification,
            ),
            const SizedBox(height: 32),
            OutlinedButton.icon(
              onPressed: _cancelAll,
              icon: const Icon(Icons.cancel, color: Colors.red),
              label: const Text('Anile Tout Notifikasyon yo',
                  style: TextStyle(color: Colors.red)),
              style: OutlinedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                side: const BorderSide(color: Colors.red),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildButton({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black87,
          padding: const EdgeInsets.all(20),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: Colors.grey[300]!),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: Colors.blue[700], size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(subtitle,
                      style: TextStyle(fontSize: 13, color: Colors.grey[600])),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
