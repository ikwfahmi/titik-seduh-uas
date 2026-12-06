import 'cafe.dart';

class VisitPlan {
  const VisitPlan({
    required this.cafe,
    required this.scheduledAt,
    required this.notificationId,
    required this.remind,
  });

  final Cafe cafe;
  final DateTime scheduledAt;
  final int notificationId;
  final bool remind;

  Map<String, dynamic> toJson() => {
    'cafe': {
      'id': cafe.id,
      'name': cafe.name,
      'address': cafe.address,
      'area': cafe.area,
      'latitude': cafe.latitude,
      'longitude': cafe.longitude,
      'gmaps_url': cafe.mapsUrl,
    },
    'scheduled_at': scheduledAt.toUtc().toIso8601String(),
    'notification_id': notificationId,
    'remind': remind,
  };

  factory VisitPlan.fromJson(Map<String, dynamic> json) {
    final cafe = json['cafe'];
    final instant = json['scheduled_at'];
    final id = json['notification_id'];
    final remind = json['remind'];
    final date = instant is String ? DateTime.tryParse(instant) : null;
    if (cafe is! Map<String, dynamic> ||
        date == null ||
        !date.isUtc ||
        id is! int ||
        id < 1 ||
        id > 2147483647 ||
        remind is! bool) {
      throw const FormatException('Rencana tersimpan tidak valid.');
    }
    return VisitPlan(
      cafe: Cafe.fromJson(cafe),
      scheduledAt: date,
      notificationId: id,
      remind: remind,
    );
  }
}
