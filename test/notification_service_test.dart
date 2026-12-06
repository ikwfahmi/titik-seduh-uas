import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:uts/models/cafe.dart';
import 'package:uts/models/visit_plan.dart';
import 'package:uts/services/notification_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('dexterous.com/flutter/local_notifications');
  final calls = <MethodCall>[];
  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          return switch (call.method) {
            'initialize' ||
            'areNotificationsEnabled' ||
            'requestNotificationsPermission' => true,
            'getNotificationAppLaunchDetails' => {
              'notificationLaunchedApp': false,
            },
            'pendingNotificationRequests' => [
              {'id': 7, 'title': 'Jadwal', 'body': 'Kafe', 'payload': '7'},
            ],
            _ => null,
          };
        });
  });
  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('native boundary schedules the chosen instant with stable id and inexact mode', () async {
    final service = NotificationService();
    await service.schedule(
      VisitPlan(
        cafe: const Cafe(id: 1, name: 'Kopi', address: 'Jl. Tunjungan'),
        scheduledAt: DateTime.utc(2028, 1, 1, 8, 30),
        notificationId: 7,
        remind: true,
      ),
    );
    final schedule =
        calls.singleWhere((call) => call.method == 'zonedSchedule').arguments
            as Map;
    expect(schedule['id'], 7);
    expect(schedule['payload'], '7');
    expect(schedule['timeZoneName'], 'Etc/UTC');
    expect(schedule['scheduledDateTime'], '2028-01-01T08:30:00');
    expect(
      (schedule['platformSpecifics'] as Map)['scheduleMode'],
      'inexactAllowWhileIdle',
    );
    expect(calls.where((call) => call.method.contains('Permission')), isEmpty);
    expect(await service.pendingIds(), {7});
    await service.cancel(7);
    expect((calls.last.arguments as Map)['id'], 7);
  });
}
