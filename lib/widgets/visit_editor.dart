import 'package:material_ui/material_ui.dart';

import '../models/cafe.dart';
import '../services/visit_store.dart';

Future<void> showVisitEditor(
  BuildContext context, {
  required Cafe cafe,
  required VisitStore visits,
}) async {
  final message = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    enableDrag: false,
    builder: (_) => _VisitEditor(cafe: cafe, visits: visits),
  );
  if (message != null && context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

class _VisitEditor extends StatefulWidget {
  const _VisitEditor({required this.cafe, required this.visits});
  final Cafe cafe;
  final VisitStore visits;
  @override
  State<_VisitEditor> createState() => _VisitEditorState();
}

class _VisitEditorState extends State<_VisitEditor> {
  late DateTime _selected;
  late bool _remind;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final previous = widget.visits.forCafe(widget.cafe.id);
    final now = DateTime.now();
    final existing = previous?.scheduledAt.toLocal().copyWith(
      second: 0,
      millisecond: 0,
      microsecond: 0,
    );
    _selected = existing != null && existing.isAfter(now)
        ? existing
        : DateTime(now.year, now.month, now.day, now.hour + 1, now.minute);
    _remind =
        widget.visits.notifications.supported && (previous?.remind ?? true);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _selected.isBefore(now) ? now : _selected,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 5, 12, 31),
    );
    if (date != null && mounted) {
      setState(
        () => _selected = DateTime(
          date.year,
          date.month,
          date.day,
          _selected.hour,
          _selected.minute,
        ),
      );
    }
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selected),
    );
    if (time != null && mounted) {
      setState(
        () => _selected = DateTime(
          _selected.year,
          _selected.month,
          _selected.day,
          time.hour,
          time.minute,
        ),
      );
    }
  }

  Future<void> _save() async {
    if (!_selected.isAfter(DateTime.now())) {
      setState(() => _error = 'Pilih tanggal dan waktu yang akan datang.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final warning = await widget.visits.save(
        widget.cafe,
        _selected,
        remind: _remind,
      );
      if (mounted) {
        Navigator.of(context).pop(warning ?? 'Rencana berhasil disimpan.');
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = error is VisitException
              ? error.message
              : 'Rencana belum dapat disimpan. Silakan coba lagi.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * .9,
        maxWidth: 640,
      ),
      child: ListView(
        shrinkWrap: true,
        padding: EdgeInsets.fromLTRB(
          24,
          24,
          24,
          24 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        children: [
          Text(
            'Atur kunjungan',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            widget.cafe.name,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 24),
          const Text('Tanggal kunjungan'),
          const SizedBox(height: 6),
          OutlinedButton.icon(
            onPressed: _saving ? null : _pickDate,
            icon: const Icon(Icons.calendar_month_outlined),
            label: Text(
              MaterialLocalizations.of(context).formatFullDate(_selected),
            ),
          ),
          const SizedBox(height: 16),
          const Text('Waktu kunjungan'),
          const SizedBox(height: 6),
          OutlinedButton.icon(
            onPressed: _saving ? null : _pickTime,
            icon: const Icon(Icons.schedule_outlined),
            label: Text(
              MaterialLocalizations.of(context).formatTimeOfDay(
                TimeOfDay.fromDateTime(_selected),
                alwaysUse24HourFormat: true,
              ),
            ),
          ),
          const SizedBox(height: 14),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text('Pengingat notifikasi'),
            subtitle: const Text('Ingatkan saat waktu kunjungan tiba.'),
            value: _remind,
            onChanged: _saving || !widget.visits.notifications.supported
                ? null
                : (value) => setState(() => _remind = value),
          ),
          Text(
            widget.visits.notifications.supported
                ? 'Waktu mengikuti zona perangkat. Pada Android, penghematan daya dapat menunda pengingat. Pastikan kafe buka sebelum berangkat.'
                : 'Rencana dapat disimpan di browser. Pengingat sistem tersedia di aplikasi Android dan iOS.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _saving ? null : _save,
            icon: _saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.event_available_outlined),
            label: Text(_saving ? 'Menyimpan…' : 'Simpan rencana'),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _saving ? null : () => Navigator.of(context).pop(),
            child: const Text('Batal'),
          ),
        ],
      ),
    ),
  );
}
