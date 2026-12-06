import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';
import 'package:uts/models/cafe.dart';
import 'package:uts/models/visit_plan.dart';
import 'package:uts/services/notification_service.dart';
import 'package:uts/services/visit_store.dart';

class FakeNotifications extends NotificationService {
  bool allowed = true;
  bool failSchedule = false, failCancel = false;
  final scheduled = <int, VisitPlan>{};
  final activeAlarms = <int>{};
  Completer<void>? hold;
  @override
  bool get supported => true;
  @override
  Future<void> initialize() async {}
  @override
  Future<bool> isEnabled() async => allowed;
  @override
  Future<bool> requestPermission() async => allowed;
  @override
  Future<Set<int>> pendingIds() async => scheduled.keys.toSet();
  @override
  Future<void> schedule(VisitPlan plan) async {
    if (hold != null) await hold!.future;
    if (failSchedule) throw StateError('Native scheduling failed');
    scheduled[plan.notificationId] = plan;
    activeAlarms.add(plan.notificationId);
  }

  @override
  Future<void> cancel(int id) async {
    if (failCancel) throw StateError('Native cancellation failed');
    scheduled.remove(id);
    activeAlarms.remove(id);
  }
}

class FailingPreferences extends InMemorySharedPreferencesStore {
  FailingPreferences(super.data) : super.withData();
  bool fail = false;
  @override
  Future<bool> setValue(String valueType, String key, Object value) async =>
      fail ? false : super.setValue(valueType, key, value);
}

const cafe = Cafe(
  id: 42,
  name: 'Kafe Pilihan',
  address: 'Jl. Tunjungan',
  latitude: -7.25,
  longitude: 112.75,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeNotifications notifications;
  late VisitStore store;
  final future = DateTime.now().add(const Duration(days: 2));
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    notifications = FakeNotifications();
    store = await VisitStore.load(notifications: notifications);
  });

  test(
    'plans survive restart with cafe snapshot and a valid stable alarm id',
    () async {
      await store.save(cafe, future);
      final plan = store.plans.single;
      expect(plan.notificationId, inInclusiveRange(1, 2147483647));
      final reloaded = await VisitStore.load(notifications: notifications);
      expect(reloaded.plans.single.cafe.name, 'Kafe Pilihan');
      expect(reloaded.plans.single.cafe.address, 'Jl. Tunjungan');
      expect(
        reloaded.plans.single.scheduledAt.isAtSameMomentAs(future),
        isTrue,
      );
      expect(reloaded.plans.single.notificationId, plan.notificationId);
    },
  );
  test(
    'editing replaces the existing plan and its alarm; deleting cancels it',
    () async {
      await store.save(cafe, future);
      final id = store.plans.single.notificationId;
      final changed = future.add(const Duration(hours: 1));
      await store.save(cafe, changed);
      expect(store.plans, hasLength(1));
      expect(notifications.scheduled.keys, [id]);
      expect(
        notifications.scheduled[id]!.scheduledAt.isAtSameMomentAs(changed),
        isTrue,
      );
      await store.remove(store.plans.single);
      expect(store.plans, isEmpty);
      expect(notifications.scheduled, isEmpty);
      expect(
        (await VisitStore.load(notifications: notifications)).plans,
        isEmpty,
      );
    },
  );
  test(
    'past schedules are rejected without saving or creating alarms',
    () async {
      await expectLater(
        store.save(cafe, DateTime(2000)),
        throwsA(isA<VisitException>()),
      );
      expect(store.plans, isEmpty);
      expect(notifications.scheduled, isEmpty);
    },
  );
  test(
    'denied permission preserves the plan with an honest unscheduled state',
    () async {
      notifications.allowed = false;
      expect(await store.save(cafe, future), isNotNull);
      expect(store.plans, hasLength(1));
      expect(store.isScheduled(store.plans.single), isFalse);
      expect(notifications.scheduled, isEmpty);
    },
  );
  test(
    'native scheduling failure keeps an editable plan without claiming success',
    () async {
      notifications.failSchedule = true;
      expect(await store.save(cafe, future), isNotNull);
      expect(store.plans, hasLength(1));
      expect(store.isScheduled(store.plans.single), isFalse);
      notifications.failSchedule = false;
      await store.refreshNotifications(repair: true);
      expect(store.isScheduled(store.plans.single), isTrue);
    },
  );
  test(
    'storage failure preserves old plan and restores its old alarm',
    () async {
      await store.save(cafe, future);
      final original = store.plans.single;
      final platform = FailingPreferences(
        await SharedPreferencesStorePlatform.instance.getAll(),
      );
      SharedPreferencesStorePlatform.instance = platform;
      platform.fail = true;
      await expectLater(
        store.save(cafe, future.add(const Duration(hours: 1))),
        throwsA(isA<VisitException>()),
      );
      expect(store.plans.single.scheduledAt.isAtSameMomentAs(future), isTrue);
      expect(
        notifications.scheduled[original.notificationId]!.scheduledAt
            .isAtSameMomentAs(future),
        isTrue,
      );
      expect(
        (await VisitStore.load(notifications: notifications))
            .plans
            .single
            .scheduledAt
            .isAtSameMomentAs(future),
        isTrue,
      );
    },
  );
  test(
    'cancellation failure keeps the plan so an alarm cannot become orphaned',
    () async {
      await store.save(cafe, future);
      notifications.failCancel = true;
      await expectLater(
        store.remove(store.plans.single),
        throwsA(isA<VisitException>()),
      );
      expect(store.plans, hasLength(1));
      expect(notifications.scheduled, hasLength(1));
    },
  );
  test('concurrent mutations cannot overwrite each other', () async {
    notifications.hold = Completer<void>();
    final saving = store.save(cafe, future);
    await Future<void>.delayed(Duration.zero);
    await expectLater(
      store.save(const Cafe(id: 9, name: 'Lain'), future),
      throwsA(isA<VisitException>()),
    );
    notifications.hold!.complete();
    await saving;
    expect(store.plans.single.cafe.id, 42);
  });
  test(
    'repair restores OS alarms even when the plugin cache survives force-stop',
    () async {
      await store.save(cafe, future);
      final id = store.plans.single.notificationId;
      notifications.activeAlarms.clear();
      final reopened = await VisitStore.load(notifications: notifications);
      await reopened.refreshNotifications(repair: true);
      expect(notifications.activeAlarms, {id});
      expect(reopened.isScheduled(reopened.plans.single), isTrue);
    },
  );
  test(
    'refresh does not rearm expired plans and cancels orphan alarms',
    () async {
      await store.save(cafe, future);
      final past = VisitPlan(
        cafe: cafe,
        scheduledAt: DateTime(2000),
        notificationId: 99,
        remind: true,
      );
      notifications.scheduled[99] = past;
      await store.refreshNotifications(repair: true);
      expect(notifications.scheduled.keys, [store.plans.single.notificationId]);
    },
  );
}
