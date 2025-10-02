

import 'dart:async';

import 'package:flutter_riverpod/legacy.dart';
import 'package:flutter_ubicacion/gps_state.dart';
import 'package:geolocator/geolocator.dart';

final gpsProvider = StateNotifierProvider<GpsNotifier, GpsState>(
  (ref) => GpsNotifier(),
);

class GpsNotifier extends StateNotifier<GpsState> {
  GpsNotifier() : super(GpsState.initial()) {
    _init();
  }

  StreamSubscription<ServiceStatus>? _gpsStatusSub;

  Future<void> _init() async {
    _listenToGpsChanges();
    await _checkGpsStatusAndPermissions();
  }

  Future<void> _checkGpsStatusAndPermissions() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      state = state.copyWith(isGpsEnabled: serviceEnabled);

      if (!serviceEnabled) return;

      final permission = await _handlePermission();
      if (permission == LocationPermission.always || permission == LocationPermission.whileInUse) {
        await _getLocation();
      }
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<LocationPermission> _handlePermission() async {
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.deniedForever) {
      state = state.copyWith(
        error: 'Permisos de ubicación denegados permanentemente',
      );
    }

    return permission;
  }

  Future<void> _getLocation() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final location = 'Lat: ${position.latitude}, Lng: ${position.longitude}';
      state = state.copyWith(location: location, error: null);
    } catch (e) {
      state = state.copyWith(error: 'Error al obtener ubicación: $e');
    }
  }

  void _listenToGpsChanges() {
    _gpsStatusSub = Geolocator.getServiceStatusStream().listen((status) async {
      final enabled = status == ServiceStatus.enabled;
      state = state.copyWith(isGpsEnabled: enabled);

      if (enabled) {
        await _checkGpsStatusAndPermissions();
      } else {
        state = state.copyWith(location: null);
      }
    });
  }

  Future<void> openLocationSettings() async {
    await Geolocator.openLocationSettings();
  }

  @override
  void dispose() {
    _gpsStatusSub?.cancel();
    super.dispose();
  }
}