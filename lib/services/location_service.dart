import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';

import '../models/coordinates.dart';

enum LocationAction { retry, settings, enableGps }

class LocationException implements Exception {
  const LocationException(this.message, {this.action = LocationAction.retry});
  final String message;
  final LocationAction action;
  @override
  String toString() => message;
}

class LocationService {
  Future<Coordinates> locate() async {
    try {
      return await _locate().timeout(const Duration(seconds: 20));
    } on TimeoutException {
      throw const LocationException(
        'Lokasi belum ditemukan. Periksa izin lokasi dan coba di area terbuka.',
      );
    }
  }

  Future<Coordinates> _locate() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw const LocationException(
          'Lokasi perangkat belum aktif. Aktifkan GPS lalu coba lagi.',
          action: LocationAction.enableGps,
        );
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        throw const LocationException(
          'Izin lokasi diblokir. Izinkan lokasi melalui pengaturan aplikasi.',
          action: LocationAction.settings,
        );
      }
      if (permission != LocationPermission.whileInUse &&
          permission != LocationPermission.always) {
        throw const LocationException(
          'Izin lokasi belum diberikan. Pencarian kafe tetap dapat digunakan.',
        );
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
      return Coordinates(position.latitude, position.longitude);
    } on TimeoutException {
      throw const LocationException(
        'Lokasi belum ditemukan. Coba di area terbuka lalu ulangi.',
      );
    } on LocationServiceDisabledException {
      throw const LocationException(
        'Aktifkan GPS lalu coba lagi.',
        action: LocationAction.enableGps,
      );
    } on PermissionDeniedException {
      throw const LocationException(
        'Izin lokasi belum diberikan. Silakan coba lagi.',
      );
    } on MissingPluginException {
      throw const LocationException(
        'Lokasi perangkat tidak tersedia pada platform ini.',
      );
    } on UnsupportedError {
      throw const LocationException(
        'Buka aplikasi melalui HTTPS atau perangkat Android untuk memakai lokasi.',
      );
    } on PlatformException {
      throw const LocationException(
        'Lokasi belum bisa dibaca. Periksa izin dan GPS perangkat.',
      );
    } on ArgumentError {
      throw const LocationException(
        'Perangkat mengembalikan koordinat yang tidak valid.',
      );
    }
  }

  Future<bool> openSettings(LocationAction action) async {
    if (kIsWeb) return false;
    try {
      return action == LocationAction.enableGps
          ? await Geolocator.openLocationSettings()
          : await Geolocator.openAppSettings();
    } on Exception {
      return false;
    }
  }
}
