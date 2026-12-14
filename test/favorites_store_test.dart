import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';
import 'package:uts/services/favorites_store.dart';

import 'visit_store_test.dart' show FailingPreferences;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  test(
    'favorites persist when a new store is loaded and can be removed',
    () async {
      final store = await FavoritesStore.load();
      await store.toggle(42);
      final reloaded = await FavoritesStore.load();
      expect(reloaded.contains(42), isTrue);
      await reloaded.toggle(42);
      expect((await FavoritesStore.load()).ids, isEmpty);
    },
  );
  test('invalid stored IDs are ignored', () async {
    SharedPreferences.setMockInitialValues({
      'titik_seduh_favorite_ids': ['abc', '42'],
    });
    expect((await FavoritesStore.load()).ids, {42});
  });
  test(
    'a failed favorite removal keeps the saved selection on reload',
    () async {
      final store = await FavoritesStore.load();
      await store.toggle(42);
      final saved = await SharedPreferencesStorePlatform.instance.getAll();
      SharedPreferencesStorePlatform.instance = FailingPreferences(saved)
        ..fail = true;
      await expectLater(store.toggle(42), throwsStateError);
      expect(store.ids, {42});
      expect((await FavoritesStore.load()).ids, {42});
    },
  );
}
