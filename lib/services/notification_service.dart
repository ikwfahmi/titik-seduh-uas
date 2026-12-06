import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../models/visit_plan.dart';

class NotificationService {
  final _plugin = FlutterLocalNotificationsPlugin();
  final openedPlan = ValueNotifier<int?>(null);
  bool _initialized = false;

  bool get supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<void> initialize() async {
    if (!supported || _initialized) return;
    final result = await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestSoundPermission: false,
          requestBadgePermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (response) {
        openedPlan.value = int.tryParse(response.payload ?? '');
      },
    );
    if (result == false) throw StateError('Notifikasi belum dapat disiapkan.');
    _initialized = true;
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp == true) {
      openedPlan.value = int.tryParse(
        launch?.notificationResponse?.payload ?? '',
      );
    }
  }

  Future<bool> isEnabled() async {
    if (!supported) return false;
    await initialize();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      return await android.areNotificationsEnabled() ?? false;
    }
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    return (await ios?.checkPermissions())?.isEnabled ?? false;
  }

  Future<bool> requestPermission() async {
    if (!supported) return false;
    await initialize();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      return await android.requestNotificationsPermission() ?? false;
    }
    return await _plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >()
            ?.requestPermissions(alert: true, sound: true, badge: false) ??
        false;
  }

  Future<Set<int>> pendingIds() async {
    if (!supported) return {};
    await initialize();
    return (await _plugin.pendingNotificationRequests())
        .map((item) => item.id)
        .toSet();
  }

  Future<void> schedule(VisitPlan plan) async {
    if (!supported) throw UnsupportedError('Pengingat sistem tidak tersedia.');
    await initialize();
    await _plugin.zonedSchedule(
      id: plan.notificationId,
      title: 'Waktunya singgah di ${plan.cafe.name}',
      body: plan.cafe.address.isEmpty
          ? 'Rencana ngopimu sudah tiba.'
          : plan.cafe.address,
      scheduledDate: tz.TZDateTime.from(plan.scheduledAt, tz.UTC),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'kunjungan_kafe',
          'Rencana Ngopi',
          channelDescription:
              'Pengingat jadwal kunjungan kafe yang kamu simpan.',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: '${plan.notificationId}',
    );
  }

  Future<void> cancel(int id) async {
    if (!supported) return;
    await initialize();
    await _plugin.cancel(id: id);
  }
}
