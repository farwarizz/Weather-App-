import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

class LocationService {
  static Future<Position?> getCurrentLocation() async {
    try {
      debugPrint('📍 LocationService started');

      // 🌐 WEB HANDLING
      if (kIsWeb) {
        debugPrint('🌐 Running on WEB');

        final permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          await Geolocator.requestPermission();
        }

        final pos = await Geolocator.getCurrentPosition(
          timeLimit: const Duration(seconds: 10),
        );

        debugPrint(
          '🌐 Web position → lat=${pos.latitude}, lon=${pos.longitude}',
        );

        // 🚫 Reject fake / default browser locations
        if (_isSuspiciousWebLocation(pos)) {
          debugPrint('🚫 Suspicious WEB location rejected');
          return null;
        }

        return pos;
      }

      // 📱 MOBILE HANDLING
      debugPrint('📱 Running on MOBILE');

      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        debugPrint('❌ Location services disabled');
        return null;
      }

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        debugPrint('❌ Location permission denied');
        return null;
      }

      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      debugPrint(
        '📱 Mobile position → lat=${pos.latitude}, lon=${pos.longitude}',
      );

      return pos;
    } catch (e) {
      debugPrint('🔥 LocationService error: $e');
      return null;
    }
  }

  /// 🚨 Detect fake / default browser locations
  static bool _isSuspiciousWebLocation(Position p) {
    // London-ish default
    if (p.latitude.abs() < 0.1 && p.longitude.abs() < 0.1) return true;

    // (0,0) – Atlantic Ocean
    if (p.latitude == 0 && p.longitude == 0) return true;

    // Very low accuracy
    if (p.accuracy > 100000) return true;

    return false;
  }
}
