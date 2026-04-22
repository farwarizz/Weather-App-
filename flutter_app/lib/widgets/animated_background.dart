import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class AnimatedBackground extends StatelessWidget {
  final int weatherId;
  final bool isNight;
  final bool enabled;
  final bool reduceMotion;

  const AnimatedBackground({
    super.key,
    required this.weatherId,
    required this.isNight,
    required this.enabled,
    required this.reduceMotion,
  });

  String _assetForWeather() {
    if (!enabled || reduceMotion) return '';

    // Thunder
    if (weatherId >= 200 && weatherId < 300) {
      return 'assets/lottie/thunder_night.json';
    }

    // Rain
    if (weatherId >= 300 && weatherId < 600) {
      return 'assets/lottie/rainy_day.json';
    }

    // Snow
    if (weatherId >= 600 && weatherId < 700) {
      return 'assets/lottie/snow_day.json';
    }

    // Mist / Fog
    if (weatherId >= 700 && weatherId < 800) {
      return 'assets/lottie/mist.json';
    }

    // Clear sky
    if (weatherId == 800) {
      return isNight
          ? 'assets/lottie/clear_night.json'
          : 'assets/lottie/clear_day.json';
    }

    // Clouds (fallback)
    return 'assets/lottie/cloud.json';
  }

  LinearGradient _backgroundGradient() {
    return isNight
        ? const LinearGradient(
            colors: [
              Color(0xFF0F2027),
              Color(0xFF203A43),
              Color(0xFF2C5364),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          )
        : const LinearGradient(
            colors: [
              Color(0xFF87CEEB),
              Color(0xFFFFFFFF),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          );
  }

  @override
  Widget build(BuildContext context) {
    final asset = _assetForWeather();

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: _backgroundGradient(),
      ),
      child: asset.isEmpty
          ? null
          : Lottie.asset(
  asset,
  fit: BoxFit.cover,
  repeat: !reduceMotion,
  frameRate: FrameRate.max,
)
    );
  }
}
