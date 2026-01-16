// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// import 'package:timezone/timezone.dart' as tz;
// import 'package:timezone/data/latest_all.dart' as tz;

// void _scheduleDailyReminder() async {
//   tz.initializeTimeZones();
//   final location = tz.local;
//   final now = tz.TZDateTime.now(location);

//   // Schedule 9:00 AM
//   tz.TZDateTime scheduleTime = tz.TZDateTime(location, now.year, now.month, now.day, 9, 0, 0);

//   // If 9 AM already passed today, schedule for tomorrow
//   if (scheduleTime.isBefore(now)) {
//     scheduleTime = scheduleTime.add(Duration(days: 1));
//   }

//   const androidDetails = AndroidNotificationDetails(
//     'daily_reminder_channel',
//     'Daily Reminder',
//     channelDescription: 'Daily check-in reminder',
//     importance: Importance.max,
//     priority: Priority.high,
//   );

//   const platformDetails = NotificationDetails(android: androidDetails);

//   await flutterLocalNotificationsPlugin.zonedSchedule(
//     1,
//     'Daily Check-in',
//     'Time for your daily mental health check-in!',
//     scheduleTime,
//     platformDetails,
//     androidAllowWhileIdle: true,
//     matchDateTimeComponents: DateTimeComponents.time, // repeat daily
//     androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle, // required
//   );
// }
