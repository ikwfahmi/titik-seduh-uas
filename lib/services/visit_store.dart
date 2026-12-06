import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/cafe.dart';
import '../models/visit_plan.dart';
import 'notification_service.dart';

class VisitException implements Exception {
  const VisitException(this.message);
  final String message;
  @override
  String toString() => message;
}

class VisitStore extends ChangeNotifier {
  VisitStore._(this._preferences, this.notifications) {
    final cafeIds = <int>{}, notificationIds = <int>{};
    for (final raw in _preferences.getStringList(_key) ?? <String>[]) {
      try {
        final json = jsonDecode(raw);
        if (json is! Map<String, dynamic>) throw const FormatException();
        final plan = VisitPlan.fromJson(json);
        if (cafeIds.contains(plan.cafe.id) ||
            notificationIds.contains(plan.notificationId)) {
          throw const FormatException();
        }
        cafeIds.add(plan.cafe.id);
        notificationIds.add(plan.notificationId);
        _plans.add(plan);
      } on FormatException {
        loadWarning = 'Sebagian rencana tersimpan tidak dapat dibaca. Rencana yang valid tetap ditampilkan.';
      }
    }
  }

  static const _key = 'titik_seduh_visit_plans';
  final SharedPreferences _preferences;
  final NotificationService notifications;
  List<VisitPlan> _plans = [];
  Set<int> _pending = {};
  bool busy = false, notificationsEnabled = false;
  String? notificationError, loadWarning;

  static Future<VisitStore> load({NotificationService? notifications}) async =>
      VisitStore._(
        await SharedPreferences.getInstance(),
        notifications ?? NotificationService(),
      );

  List<VisitPlan> get plans => List.unmodifiable(
    [..._plans]..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt)),
  );

  VisitPlan? forCafe(int id) {
    for (final plan in _plans) {
      if (plan.cafe.id == id) return plan;
    }
    return null;
  }

  bool isScheduled(VisitPlan plan) =>
      notificationsEnabled && _pending.contains(plan.notificationId);

  void _begin() {
    if (busy) {
      throw const VisitException('Tunggu sampai perubahan sebelumnya selesai.');
    }
    busy = true;
    notifyListeners();
  }

  Future<void> _persist(List<VisitPlan> updated) async {
    try {
      if (!await _preferences.setStringList(
        _key,
        updated.map((plan) => jsonEncode(plan.toJson())).toList(),
      )) {
        throw const VisitException('Rencana belum berhasil disimpan.');
      }
    } catch (_) {
      // SharedPreferences mengubah cache sebelum hasil tulis diketahui.
      await _preferences.reload();
      throw const VisitException(
        'Penyimpanan gagal. Rencana sebelumnya tetap dipertahankan.',
      );
    }
  }

  Future<void> _restore(VisitPlan? previous, bool wasScheduled) async {
    if (previous == null || !wasScheduled) return;
    try {
      await notifications.schedule(previous);
      _pending.add(previous.notificationId);
    } catch (_) {
      _pending.remove(previous.notificationId);
      notificationError = 'Pengingat sebelumnya belum dapat dipulihkan. Buka Rencana untuk mencoba lagi.';
    }
  }

  Future<String?> save(
    Cafe cafe,
    DateTime scheduledAt, {
    bool remind = true,
  }) async {
    if (!scheduledAt.isAfter(DateTime.now())) {
      throw const VisitException('Pilih tanggal dan waktu yang akan datang.');
    }
    _begin();
    try {
      String? warning;
      notificationsEnabled = false;
      if (notifications.supported) {
        try {
          notificationsEnabled = remind
              ? await notifications.requestPermission()
              : await notifications.isEnabled();
        } catch (_) {
          warning = 'Rencana tersimpan, tetapi layanan notifikasi belum bisa diakses.';
        }
      }
      if (!scheduledAt.isAfter(DateTime.now())) {
        throw const VisitException(
          'Waktu pilihan sudah berlalu. Pilih waktu baru.',
        );
      }
      final previous = forCafe(cafe.id);
      final id =
          previous?.notificationId ??
          _plans.fold<int>(
                0,
                (max, plan) =>
                    plan.notificationId > max ? plan.notificationId : max,
              ) +
              1;
      if (id > 2147483647) {
        throw const VisitException(
          'Batas pengingat tercapai. Hapus rencana lama terlebih dahulu.',
        );
      }
      final plan = VisitPlan(
        cafe: cafe,
        scheduledAt: scheduledAt.toUtc(),
        notificationId: id,
        remind: remind,
      );
      final wasScheduled =
          previous != null &&
          notifications.supported &&
          (await notifications.pendingIds()).contains(previous.notificationId);
      if (previous != null && notifications.supported) {
        await notifications.cancel(previous.notificationId);
        _pending.remove(previous.notificationId);
      }
      final updated = [
        ..._plans.where((entry) => entry.cafe.id != cafe.id),
        plan,
      ];
      try {
        await _persist(updated);
      } catch (_) {
        await _restore(previous, wasScheduled);
        rethrow;
      }
      _plans = updated;
      if (remind && notificationsEnabled) {
        try {
          await notifications.schedule(plan);
          _pending = await notifications.pendingIds();
        } catch (_) {
          _pending.remove(id);
          warning = 'Rencana tersimpan, tetapi pengingat belum terjadwal. Coba lagi melalui halaman Rencana.';
        }
      } else if (remind) {
        warning ??= notifications.supported
            ? 'Rencana tersimpan tanpa notifikasi. Izinkan notifikasi lalu atur kembali pengingat.'
            : 'Rencana tersimpan. Pengingat sistem tersedia di aplikasi Android dan iOS.';
      }
      notificationError = warning;
      return warning;
    } on VisitException {
      rethrow;
    } catch (_) {
      throw const VisitException(
        'Perubahan belum disimpan karena pengingat lama belum bisa diperbarui. Coba lagi.',
      );
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> remove(VisitPlan plan) async {
    _begin();
    try {
      final wasScheduled =
          notifications.supported &&
          (await notifications.pendingIds()).contains(plan.notificationId);
      if (notifications.supported) {
        await notifications.cancel(plan.notificationId);
      }
      _pending.remove(plan.notificationId);
      final updated = _plans
          .where((entry) => entry.notificationId != plan.notificationId)
          .toList();
      try {
        await _persist(updated);
      } catch (_) {
        await _restore(plan, wasScheduled);
        rethrow;
      }
      _plans = updated;
    } on VisitException {
      rethrow;
    } catch (_) {
      throw const VisitException(
        'Pengingat belum bisa dibatalkan. Rencana tetap disimpan; silakan coba lagi.',
      );
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> refreshNotifications({bool repair = false}) async {
    if (busy) return;
    _begin();
    try {
      notificationsEnabled = await notifications.isEnabled();
      _pending = await notifications.pendingIds();
      if (repair && notifications.supported) {
        for (final id in _pending.toList()) {
          if (!_plans.any((plan) => plan.notificationId == id && plan.remind)) {
            await notifications.cancel(id);
          }
        }
        if (notificationsEnabled) {
          for (final plan in _plans) {
            if (plan.remind && plan.scheduledAt.isAfter(DateTime.now())) {
              // Cache plugin dapat bertahan meskipun force-stop menghapus alarm OS.
              await notifications.schedule(plan);
            }
          }
        }
        _pending = await notifications.pendingIds();
      }
      notificationError = null;
    } catch (_) {
      _pending = {};
      notificationError = 'Status pengingat belum dapat diperiksa. Coba lagi untuk memastikan notifikasi terjadwal.';
    } finally {
      busy = false;
      notifyListeners();
    }
  }
}
