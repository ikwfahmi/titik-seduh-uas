import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uts/app.dart';
import 'package:uts/models/cafe.dart';
import 'package:uts/models/coordinates.dart';
import 'package:uts/services/cafe_service.dart';
import 'package:uts/services/favorites_store.dart';
import 'package:uts/services/location_service.dart';
import 'package:uts/services/visit_store.dart';
import 'package:uts/widgets/visit_editor.dart';

import 'visit_store_test.dart' show FakeNotifications;

class FixedLocation extends LocationService {
  bool denied = false;
  int requests = 0;
  @override
  Future<Coordinates> locate() async {
    requests++;
    if (denied) throw const LocationException('Izin lokasi belum diberikan.');
    return Coordinates(0, 0);
  }
}

class DeferredPermissionNotifications extends FakeNotifications {
  final permission = Completer<bool>();

  @override
  Future<bool> requestPermission() => permission.future;
}

const payload = '''[
 {"id":1,"name":"Kafe Jauh","latitude":2,"longitude":0,"gmaps_review_count":100},
 {"id":2,"name":"Kafe Dekat","latitude":1,"longitude":0,"gmaps_review_count":2}
]''';

final scrollable = find
    .byWidgetPredicate(
      (widget) =>
          widget is Scrollable && widget.axisDirection == AxisDirection.down,
    )
    .first;

void main() {
  late VisitStore visits;
  late FixedLocation location;
  var requests = 0;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    visits = await VisitStore.load(notifications: FakeNotifications());
    location = FixedLocation();
    requests = 0;
  });

  Future<void> launch(
    WidgetTester tester, {
    int status = 200,
    double scale = 1,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final service = CafeService(
      client: MockClient((_) async {
        requests++;
        return http.Response(payload, status);
      }),
    );
    addTearDown(service.close);
    await tester.pumpWidget(
      TitikSeduhApp(
        favorites: await FavoritesStore.load(),
        visits: visits,
        locationService: location,
        service: service,
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'GPS is requested only by action and nearest sorting never repeats GET',
    (tester) async {
      await launch(tester);
      expect(location.requests, 0);
      await tester.scrollUntilVisible(
        find.text('Gunakan lokasi saya'),
        120,
        scrollable: scrollable,
      );
      await tester.tap(find.text('Gunakan lokasi saya'));
      await tester.pumpAndSettle();
      expect(location.requests, 1);
      expect(requests, 1);
      expect(find.text('2 tempat ditemukan · Terdekat'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Kafe Dekat'),
        120,
        scrollable: scrollable,
      );
      expect(find.textContaining('111.2 km'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('denied GPS keeps normal cafe search usable', (tester) async {
    location.denied = true;
    await launch(tester);
    await tester.scrollUntilVisible(
      find.text('Gunakan lokasi saya'),
      120,
      scrollable: scrollable,
    );
    await tester.tap(find.text('Gunakan lokasi saya'));
    await tester.pumpAndSettle();
    expect(find.text('Izin lokasi belum diberikan.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Dekat');
    await tester.pumpAndSettle();
    expect(find.text('1 tempat ditemukan · Ulasan terbanyak'), findsOneWidget);
    expect(requests, 1);
  });

  testWidgets('local plans remain readable when the cafe API fails', (
    tester,
  ) async {
    await visits.save(
      const Cafe(id: 10, name: 'Kafe Tersimpan'),
      DateTime.now().add(const Duration(days: 1)),
      remind: false,
    );
    await launch(tester, status: 500);
    await tester.tap(find.text('Rencana'));
    await tester.pumpAndSettle();
    expect(find.text('Rencana ngopi'), findsOneWidget);
    expect(find.text('Kafe Tersimpan'), findsOneWidget);
    expect(requests, 1);
    await tester.tap(find.byTooltip('Hapus rencana'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(visits.plans, hasLength(1));
    await tester.tap(find.byTooltip('Hapus rencana'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();
    expect(visits.plans, isEmpty);
    expect(find.text('Belum ada rencana ngopi'), findsOneWidget);
  });

  testWidgets(
    'plans can be edited from Favorites navigation during an API error',
    (tester) async {
      const cafe = Cafe(id: 10, name: 'Kafe Tersimpan');
      final date = DateTime.now().add(const Duration(days: 2));
      final scheduled = DateTime(date.year, date.month, date.day, 10, 30);
      await visits.save(cafe, scheduled, remind: false);
      await launch(tester, status: 503);
      await tester.tap(find.text('Favorit'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rencana'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ubah jadwal'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Simpan rencana'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Simpan rencana'));
      await tester.pumpAndSettle();
      expect(find.text('Pengingat terjadwal'), findsOneWidget);
      final reopened = await VisitStore.load(
        notifications: FakeNotifications(),
      );
      expect(reopened.plans.single.scheduledAt.toLocal(), scheduled);
      expect(reopened.plans.single.remind, isTrue);
      expect(requests, 1);
    },
  );

  testWidgets('empty plans lead to a cafe and back with the saved visit', (
    tester,
  ) async {
    await launch(tester);
    await tester.tap(find.text('Rencana'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada rencana ngopi'), findsOneWidget);
    await tester.tap(find.text('Pilih kafe'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Kafe Jauh'),
      160,
      scrollable: scrollable,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kafe Jauh'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Atur kunjungan'),
      180,
      scrollable: scrollable,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Atur kunjungan'));
    await tester.pumpAndSettle();
    expect(find.text('Tanggal kunjungan'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Simpan rencana'),
      150,
      scrollable: find
          .byWidgetPredicate(
            (widget) =>
                widget is Scrollable &&
                widget.axisDirection == AxisDirection.down,
          )
          .last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan rencana'));
    await tester.pumpAndSettle();
    expect(visits.plans.single.cafe.id, 1);
    final saved = visits.plans.single.scheduledAt;
    expect(saved.microsecondsSinceEpoch % Duration.microsecondsPerMinute, 0);
    expect(visits.isScheduled(visits.plans.single), isTrue);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rencana'));
    await tester.pumpAndSettle();
    expect(find.text('Rencana ngopi'), findsOneWidget);
    expect(find.text('Kafe Jauh'), findsOneWidget);
    expect(find.text('Pengingat terjadwal'), findsOneWidget);
    expect(requests, 1);
  });

  testWidgets('Escape closes an idle visit editor without saving', (
    tester,
  ) async {
    await launch(tester);
    final editing = showVisitEditor(
      tester.element(find.byType(Scaffold).first),
      cafe: const Cafe(id: 1, name: 'Kafe Jauh'),
      visits: visits,
    );
    await tester.pumpAndSettle();
    expect(find.text('Tanggal kunjungan'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(find.text('Tanggal kunjungan'), findsNothing);
    expect(visits.plans, isEmpty);
    await editing;
  });

  testWidgets(
    'saving blocks Escape, barrier and back until the plan is saved',
    (tester) async {
      final notifications = DeferredPermissionNotifications();
      visits = await VisitStore.load(notifications: notifications);
      await launch(tester);
      final editing = showVisitEditor(
        tester.element(find.byType(Scaffold).first),
        cafe: const Cafe(id: 1, name: 'Kafe Jauh'),
        visits: visits,
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Simpan rencana'),
        150,
        scrollable: find
            .byWidgetPredicate(
              (widget) =>
                  widget is Scrollable &&
                  widget.axisDirection == AxisDirection.down,
            )
            .last,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Simpan rencana'));
      await tester.pump();
      expect(find.text('Menyimpan…'), findsOneWidget);
      expect(visits.plans, isEmpty);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Menyimpan…'), findsOneWidget);

      await tester.tapAt(const Offset(10, 10));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Menyimpan…'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Menyimpan…'), findsOneWidget);

      notifications.permission.complete(true);
      await tester.pumpAndSettle();
      await editing;
      expect(find.text('Tanggal kunjungan'), findsNothing);
      expect(find.text('Rencana berhasil disimpan.'), findsOneWidget);
      final reopened = await VisitStore.load(
        notifications: FakeNotifications(),
      );
      expect(reopened.plans.single.cafe.id, 1);
    },
  );

  testWidgets('notification opens plans above the current detail route', (
    tester,
  ) async {
    await launch(tester);
    await tester.scrollUntilVisible(
      find.text('Kafe Jauh'),
      160,
      scrollable: scrollable,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kafe Jauh'));
    await tester.pumpAndSettle();
    visits.notifications.openedPlan.value = 1;
    await tester.pumpAndSettle();
    expect(find.text('Rencana ngopi'), findsOneWidget);
    expect(find.text('Detail kafe'), findsNothing);
  });
  testWidgets('plan screen and editor fit large text on a narrow display', (
    tester,
  ) async {
    await visits.save(
      const Cafe(id: 10, name: 'Kafe dengan nama panjang yang tetap terbaca'),
      DateTime.now().add(const Duration(days: 1)),
      remind: false,
    );
    await launch(tester, scale: 2);
    tester.view.physicalSize = const Size(320, 740);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rencana'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(
      find.text('Ubah jadwal'),
      120,
      scrollable: scrollable,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ubah jadwal'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Simpan rencana'),
      150,
      scrollable: find
          .byWidgetPredicate(
            (widget) =>
                widget is Scrollable &&
                widget.axisDirection == AxisDirection.down,
          )
          .last,
    );
    expect(tester.takeException(), isNull);
  });
}
