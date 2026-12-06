import 'package:flutter_test/flutter_test.dart';
import 'package:uts/models/cafe.dart';
import 'package:uts/models/cafe_query.dart';
import 'package:uts/models/coordinates.dart';

void main() {
  test('distance is measured in metres and zero is a valid coordinate', () {
    final origin = Coordinates(0, 0);
    expect(origin.distanceTo(Coordinates(1, 0)), closeTo(111195, 20));
    expect(origin.distanceTo(Coordinates(0, 0)), 0);
    expect(
      Coordinates(0, 179).distanceTo(Coordinates(0, -179)),
      closeTo(222390, 40),
    );
  });

  test('invalid coordinates never become a distance or a fallback map', () {
    for (final coordinates in [
      (91.0, 112.0),
      (-7.0, 181.0),
      (double.nan, 112.0),
      (-7.0, double.infinity),
    ]) {
      expect(
        () => Coordinates(coordinates.$1, coordinates.$2),
        throwsArgumentError,
      );
      final cafe = Cafe(
        id: 1,
        name: 'Koordinat rusak',
        latitude: coordinates.$1,
        longitude: coordinates.$2,
      );
      expect(cafe.distanceFrom(Coordinates(-7.25, 112.75)), isNull);
      expect(cafe.mapsUri, isNull);
    }
  });

  test(
    'nearest sort composes with filters and leaves missing locations last',
    () {
      final cafes = [
        const Cafe(id: 1, name: 'Tanpa lokasi', reviewCount: 900, rating: 4.5),
        const Cafe(id: 2, name: 'Jauh', latitude: 2, longitude: 0, rating: 4.5),
        const Cafe(
          id: 3,
          name: 'Dekat',
          latitude: 1,
          longitude: 0,
          rating: 4.5,
        ),
        const Cafe(id: 4, name: 'Tidak cocok', latitude: 0, longitude: 0),
      ];
      expect(
        filterCafes(
          cafes,
          sort: CafeSort.distance,
          origin: Coordinates(0, 0),
          highlyRated: true,
          favoriteIds: {1, 2, 3, 4},
        ).map((cafe) => cafe.id),
        [3, 2, 1],
      );
      expect(cafes.first.id, 1);
      expect(filterCafes(cafes, sort: CafeSort.distance).first.id, 1);
    },
  );
}
