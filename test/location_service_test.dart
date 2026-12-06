import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:uts/services/location_service.dart';

class TestGeolocator extends GeolocatorPlatform {
  bool enabled = true;
  LocationPermission permission = LocationPermission.whileInUse;
  int requests = 0;
  Completer<Position>? hold;

  @override
  Future<bool> isLocationServiceEnabled() async => enabled;
  @override
  Future<LocationPermission> checkPermission() async => permission;
  @override
  Future<LocationPermission> requestPermission() async => permission;
  @override
  Future<Position> getCurrentPosition({
    LocationSettings? locationSettings,
  }) async {
    requests++;
    if (hold != null) return hold!.future;
    return Position(
      longitude: 112.75,
      latitude: -7.25,
      timestamp: DateTime.now(),
      accuracy: 15,
      altitude: 0,
      heading: 0,
      speed: 0,
      speedAccuracy: 0,
      altitudeAccuracy: 0,
      headingAccuracy: 0,
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late GeolocatorPlatform original;
  late TestGeolocator platform;
  setUp(() {
    original = GeolocatorPlatform.instance;
    platform = TestGeolocator();
    GeolocatorPlatform.instance = platform;
  });
  tearDown(() => GeolocatorPlatform.instance = original);

  test('one explicit request obtains the current coordinates', () async {
    final point = await LocationService().locate();
    expect(point.latitude, -7.25);
    expect(point.longitude, 112.75);
    expect(platform.requests, 1);
  });
  test('disabled GPS does not request a position', () async {
    platform.enabled = false;
    await expectLater(
      LocationService().locate(),
      throwsA(isA<LocationException>()),
    );
    expect(platform.requests, 0);
  });
  testWidgets('unresponsive GPS reaches the application timeout', (
    tester,
  ) async {
    platform.hold = Completer<Position>();
    var finished = false;
    Object? failure;
    final request = LocationService().locate().then<void>(
      (_) {},
      onError: (Object error) {
        failure = error;
        finished = true;
      },
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 21));
    expect(finished, isTrue);
    expect(failure, isA<LocationException>());
    platform.hold!.completeError(TimeoutException('late result'));
    await request;
  });
  for (final permission in [
    LocationPermission.denied,
    LocationPermission.deniedForever,
  ]) {
    test('permission $permission never fabricates a position', () async {
      platform.permission = permission;
      await expectLater(
        LocationService().locate(),
        throwsA(isA<LocationException>()),
      );
      expect(platform.requests, 0);
    });
  }
}
