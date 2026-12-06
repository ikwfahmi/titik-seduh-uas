import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/visit_plan.dart';
import '../services/visit_store.dart';
import '../theme/app_theme.dart';
import '../widgets/map_button.dart';
import '../widgets/state_message.dart';
import '../widgets/visit_editor.dart';

class VisitScreen extends StatefulWidget {
  const VisitScreen({super.key, required this.visits, required this.onExplore});
  final VisitStore visits;
  final VoidCallback onExplore;
  @override
  State<VisitScreen> createState() => _VisitScreenState();
}

class _VisitScreenState extends State<VisitScreen> {
  late final Timer _timer;
  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(
      const Duration(minutes: 1),
      (_) => widget.visits.refreshNotifications(),
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  Future<void> _remove(VisitPlan plan) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus rencana?'),
        content: Text(
          'Kunjungan ke ${plan.cafe.name} dan pengingatnya akan dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await widget.visits.remove(plan);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Rencana dan pengingat dibatalkan.')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error is VisitException
                  ? error.message
                  : 'Rencana belum dapat dihapus. Coba lagi.',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    bottom: false,
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListenableBuilder(
          listenable: widget.visits,
          builder: (context, _) {
            final plans = widget.visits.plans;
            final now = DateTime.now();
            final upcoming = plans
                .where((plan) => plan.scheduledAt.isAfter(now))
                .length;
            return RefreshIndicator(
              onRefresh: () => widget.visits.refreshNotifications(repair: true),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(22, 24, 22, 32),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Rencana ngopi',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Periksa pengingat',
                        onPressed: widget.visits.busy
                            ? null
                            : () => widget.visits.refreshNotifications(
                                repair: true,
                              ),
                        icon: const Icon(Icons.refresh_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$upcoming kunjungan mendatang. Jadwal tersimpan di perangkat ini.',
                    style: const TextStyle(color: AppTheme.muted),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.visits.notifications.supported
                        ? 'Pengingat mengikuti izin notifikasi perangkat. Pada Android, waktu tampil dapat tertunda oleh penghematan daya.'
                        : 'Pengingat sistem tersedia di aplikasi Android dan iOS. Di browser, rencana tetap tersimpan tanpa notifikasi terjadwal.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  if (widget.visits.busy)
                    const Padding(
                      padding: EdgeInsets.only(top: 12),
                      child: LinearProgressIndicator(),
                    ),
                  if (widget.visits.loadWarning != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(widget.visits.loadWarning!),
                    ),
                  if (widget.visits.notificationError != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          widget.visits.notificationError!,
                          style: const TextStyle(color: AppTheme.orange),
                        ),
                      ),
                    ),
                  if (plans.isEmpty)
                    StateMessage(
                      icon: Icons.event_note_outlined,
                      title: 'Belum ada rencana ngopi',
                      message: 'Pilih kafe di Jelajahi, buka detailnya, lalu atur tanggal dan waktu kunjungan.',
                      actionLabel: 'Pilih kafe',
                      onAction: widget.onExplore,
                    ),
                  for (final plan in plans)
                    Padding(
                      padding: const EdgeInsets.only(top: 20),
                      child: _planCard(context, plan, now),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    ),
  );

  Widget _planCard(BuildContext context, VisitPlan plan, DateTime now) {
    final local = plan.scheduledAt.toLocal();
    final past = !plan.scheduledAt.isAfter(now);
    final status = past
        ? 'Waktu kunjungan sudah berlalu'
        : !plan.remind
        ? 'Tanpa pengingat notifikasi'
        : widget.visits.isScheduled(plan)
        ? 'Pengingat terjadwal'
        : 'Pengingat belum aktif';
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  plan.cafe.name,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              IconButton(
                tooltip: 'Hapus rencana',
                onPressed: widget.visits.busy ? null : () => _remove(plan),
                icon: const Icon(Icons.delete_outline_rounded),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            plan.cafe.address.isEmpty ? plan.cafe.areaLabel : plan.cafe.address,
            style: const TextStyle(color: AppTheme.muted),
          ),
          const SizedBox(height: 16),
          Text(
            MaterialLocalizations.of(context).formatFullDate(local),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            '${MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(local), alwaysUse24HourFormat: true)} · ${local.timeZoneName}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          Text(status, style: const TextStyle(color: AppTheme.orange)),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              OutlinedButton.icon(
                onPressed: widget.visits.busy
                    ? null
                    : () => showVisitEditor(
                        context,
                        cafe: plan.cafe,
                        visits: widget.visits,
                      ),
                icon: const Icon(Icons.edit_calendar_outlined, size: 20),
                label: const Text('Ubah jadwal'),
              ),
              MapButton(cafe: plan.cafe, compact: true),
            ],
          ),
        ],
      ),
    );
  }
}
