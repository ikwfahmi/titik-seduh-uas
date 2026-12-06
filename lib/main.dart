import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'services/favorites_store.dart';
import 'services/visit_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final favorites = await FavoritesStore.load();
  final visits = await VisitStore.load();
  runApp(TitikSeduhApp(favorites: favorites, visits: visits));
}
