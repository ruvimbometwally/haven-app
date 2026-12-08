import 'dart:convert';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart'
    as notifications;
import 'package:flutter/foundation.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/flutter_flow/nav/nav.dart';

class NotificationManager {
  static final NotificationManager _instance = NotificationManager._internal();
  factory NotificationManager() => _instance;
  NotificationManager._internal();

  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final notifications.FlutterLocalNotificationsPlugin _localNotifications =
      notifications.FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;

    if (kIsWeb) return;

    // 1. Initialize Timezones (for scheduling)
    tz.initializeTimeZones();

    // 2. Request Permissions (iOS)
    await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // 3. Initialize Local Notifications (for foreground & scheduling)
    const androidSettings =
        notifications.AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = notifications.DarwinInitializationSettings();
    const initSettings = notifications.InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    // Create the high importance channel for Android
    const androidNotificationChannel = notifications.AndroidNotificationChannel(
      'high_importance_channel', // id
      'High Importance Notifications', // title
      description: 'This channel is used for important notifications.', // description
      importance: notifications.Importance.max,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
            notifications.AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(androidNotificationChannel);

    await _localNotifications.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: (details) {
        // Foreground notification tapped: open the related screen.
        final payload = details.payload;
        if (payload != null && payload.isNotEmpty) {
          try {
            final data =
                Map<String, dynamic>.from(jsonDecode(payload) as Map);
            _handleNotificationTap(data);
          } catch (e) {
            debugPrint('Could not parse notification payload: $e');
          }
        }
      },
    );

    // 4. Listen for Token Refreshes
    _fcm.onTokenRefresh.listen(_saveTokenToFirestore);

    // 5. Listen for Auth State Changes (to save token after login)
    FirebaseAuth.instance.authStateChanges().listen((user) async {
      if (user != null) {
        final token = await _fcm.getToken();
        if (token != null) {
          await _saveTokenToFirestore(token);
        }
      }
    });

    // 6. Handle Foreground Messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // 7. Handle notification taps while the app is in the background.
    FirebaseMessaging.onMessageOpenedApp.listen(
      (message) => _handleNotificationTap(message.data),
    );

    // 8. Handle a tap that launched the app from a terminated state.
    FirebaseMessaging.instance.getInitialMessage().then((message) {
      if (message != null) {
        _handleNotificationTap(message.data);
      }
    });

    // 9. Save Initial Token
    final token = await _fcm.getToken();
    if (token != null) {
      await _saveTokenToFirestore(token);
    }

    _isInitialized = true;
  }

  Future<void> _saveTokenToFirestore(String token) async {
    if (!loggedIn || currentUserReference == null) return;

    await currentUserReference!.update({'fcm_token': token});
    debugPrint('FCM Token saved: $token');
  }

  void _handleForegroundMessage(RemoteMessage message) {
    RemoteNotification? notification = message.notification;
    AndroidNotification? android = message.notification?.android;

    if (notification != null) {
      _localNotifications.show(
        id: notification.hashCode,
        title: notification.title,
        body: notification.body,
        payload: jsonEncode(message.data),
        notificationDetails: notifications.NotificationDetails(
          android: notifications.AndroidNotificationDetails(
            'high_importance_channel',
            'High Importance Notifications',
            importance: notifications.Importance.max,
            priority: notifications.Priority.high,
            icon: android?.smallIcon,
          ),
          iOS: const notifications.DarwinNotificationDetails(),
        ),
      );
    }
  }

  /// Schedules a local notification for an event
  Future<void> scheduleEventReminder({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    if (scheduledDate.isBefore(DateTime.now())) return;

    await _localNotifications.zonedSchedule(
      id: id,
      title: title,
      body: body,
      payload: jsonEncode({'type': 'calendar'}),
      scheduledDate: tz.TZDateTime.from(scheduledDate, tz.local),
      notificationDetails: const notifications.NotificationDetails(
        android: notifications.AndroidNotificationDetails(
          'event_reminders',
          'Event Reminders',
          importance: notifications.Importance.high,
          priority: notifications.Priority.high,
        ),
        iOS: notifications.DarwinNotificationDetails(),
      ),
      androidScheduleMode: notifications.AndroidScheduleMode.exactAllowWhileIdle,
    );
    debugPrint('Scheduled reminder for $title at $scheduledDate');
  }

  Future<void> cancelReminder(int id) async {
    if (kIsWeb) return;
    await _localNotifications.cancel(id: id);
  }

  Future<void> syncEventReminders(List<EventsRecord> events) async {
    if (kIsWeb) return;

    // Clear all existing reminders to avoid duplicates
    await _localNotifications.cancelAll();

    final now = DateTime.now();
    for (var event in events) {
      if (event.startTime == null) continue;

      // Calculate next occurrence for recurring events or just the start time
      DateTime? nextTime;
      if (event.repeatMode == 'None') {
        nextTime = event.startTime;
      } else {
        nextTime = event.startTime;
        while (nextTime!.isBefore(now)) {
          if (event.repeatMode == 'Daily') {
            nextTime = nextTime.add(const Duration(days: 1));
          } else if (event.repeatMode == 'Weekly') {
            nextTime = nextTime.add(const Duration(days: 7));
          } else if (event.repeatMode == 'Monthly') {
            nextTime = DateTime(nextTime.year, nextTime.month + 1, nextTime.day,
                nextTime.hour, nextTime.minute);
          } else if (event.repeatMode == 'Yearly') {
            nextTime = DateTime(nextTime.year + 1, nextTime.month, nextTime.day,
                nextTime.hour, nextTime.minute);
          } else {
            break;
          }
        }
      }

      if (nextTime != null && nextTime.isAfter(now)) {
        final reminderTime = nextTime.subtract(const Duration(hours: 1));
        if (reminderTime.isAfter(now)) {
          await scheduleEventReminder(
            id: event.reference.id.hashCode,
            title: 'Upcoming Event: ${event.title}',
            body: event.isAllDay ? 'Happening today!' : 'Starts in 1 hour',
            scheduledDate: reminderTime,
          );
        }
      }
    }
  }

  /// Maps a notification `type` to the screen it should open.
  /// Route names must match the names in `lib/flutter_flow/nav/nav.dart`.
  String _routeNameForType(String? type) {
    switch (type) {
      case 'chat':
        return 'Conversations';
      case 'calendar':
        return 'SharedCalendar';
      case 'connection':
        return 'PartnerConnection';
      case 'appreciation':
      case 'journal':
        return 'AppreciationJournal';
      case 'mood':
      case 'prompt':
      default:
        return 'HomeDashboard';
    }
  }

  /// Opens the screen related to a tapped notification. Retries briefly
  /// because a tap can arrive before the router is ready (e.g. the app
  /// was launched from a terminated state by the tap).
  Future<void> _handleNotificationTap(Map<String, dynamic> data) async {
    final routeName = _routeNameForType(data['type'] as String?);
    for (var attempt = 0; attempt < 20; attempt++) {
      final context = appNavigatorKey.currentContext;
      if (context != null) {
        context.goNamed(routeName);
        return;
      }
      await Future.delayed(const Duration(milliseconds: 500));
    }
    debugPrint('Could not navigate to $routeName: router not ready');
  }

  /// Sends a request to trigger a notification via a 'notifications' collection.
  Future<void> triggerNotification({
    required String recipientUid,
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    debugPrint('Triggering notification for $recipientUid: $title - $body');
    
    try {
      await FirebaseFirestore.instance.collection('notifications').add({
        'recipient_uid': recipientUid,
        'title': title,
        'body': body,
        'data': data ?? {},
        'created_at': FieldValue.serverTimestamp(),
        'status': 'pending', // Cloud function will update this to 'sent'
      });
    } catch (e) {
      debugPrint('Error writing notification to Firestore: $e');
    }
  }

  // Specific helpers for TrueLuv
  Future<void> notifyNewMessage(String partnerUid, String messageText) async {
    await triggerNotification(
      recipientUid: partnerUid,
      title: 'New Message from ${currentUserDisplayName.split(' ').first}',
      body: messageText,
      data: {'type': 'chat'},
    );
  }

  Future<void> notifyMoodUpdate(String partnerUid, String mood) async {
    await triggerNotification(
      recipientUid: partnerUid,
      title: '${currentUserDisplayName.split(' ').first} updated their mood',
      body: 'Feeling $mood',
      data: {'type': 'mood'},
    );
  }

  Future<void> notifyPromptAnswer(String partnerUid, String promptTitle) async {
    await triggerNotification(
      recipientUid: partnerUid,
      title: '${currentUserDisplayName.split(' ').first} answered a prompt',
      body: 'See what they said about "$promptTitle"',
      data: {'type': 'prompt'},
    );
  }

  Future<void> notifyNewEvent(String partnerUid, String eventTitle) async {
    await triggerNotification(
      recipientUid: partnerUid,
      title: 'New Event Added',
      body:
          '${currentUserDisplayName.split(' ').first} added "$eventTitle" to your calendar',
      data: {'type': 'calendar'},
    );
  }

  Future<void> notifyNewAppreciation(String partnerUid) async {
    await triggerNotification(
      recipientUid: partnerUid,
      title:
          'New Appreciation from ${currentUserDisplayName.split(' ').first}',
      body: 'See what they appreciate about you',
      data: {'type': 'appreciation'},
    );
  }

  Future<void> notifyNewJournalEntry(
      String partnerUid, String entryTitle) async {
    await triggerNotification(
      recipientUid: partnerUid,
      title:
          '${currentUserDisplayName.split(' ').first} added a journal entry',
      body: entryTitle.isNotEmpty
          ? '"$entryTitle"'
          : 'Read their latest reflection',
      data: {'type': 'journal'},
    );
  }
}

final luvNotifications = NotificationManager();
