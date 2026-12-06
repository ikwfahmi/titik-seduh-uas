import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'services/cafe_service.dart';
import 'services/favorites_store.dart';
import 'services/location_service.dart';
import 'services/visit_store.dart';
import 'theme/app_theme.dart';

class TitikSeduhApp extends StatelessWidget {
  const TitikSeduhApp({
    super.key,
    required this.favorites,
    required this.visits,
    this.service,
    this.locationService,
  });
  final FavoritesStore favorites;
  final VisitStore visits;
  final CafeService? service;
  final LocationService? locationService;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Titik Seduh',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    locale: const Locale('id', 'ID'),
    supportedLocales: const [Locale('id', 'ID')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: HomeScreen(
      favorites: favorites,
      visits: visits,
      service: service,
      locationService: locationService,
    ),
  );
}
