import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/cafe.dart';

class MapButton extends StatelessWidget {
  const MapButton({super.key, required this.cafe, this.compact = false});
  final Cafe cafe;
  final bool compact;

  Future<void> _open(BuildContext context) async {
    final uri = cafe.mapsUri;
    if (uri == null) return;
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } catch (_) {
      // Tautan tetap dapat disalin ketika aplikasi peta tidak tersedia.
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Peta belum bisa dibuka.'),
        action: SnackBarAction(
          label: 'Salin tautan',
          onPressed: () => Clipboard.setData(ClipboardData(text: '$uri')),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => compact
      ? OutlinedButton.icon(
          onPressed: cafe.mapsUri == null ? null : () => _open(context),
          icon: const Icon(Icons.near_me_outlined, size: 20),
          label: const Text('Buka peta'),
        )
      : FilledButton.icon(
          onPressed: cafe.mapsUri == null ? null : () => _open(context),
          icon: const Icon(Icons.near_me_outlined, size: 20),
          label: const Text('Buka di Google Maps'),
        );
}
