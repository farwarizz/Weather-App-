import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/weather_response.dart';
import '../utils/formatters.dart';

class WeatherCard extends StatelessWidget {
  final WeatherResponse weather;
  final bool useCelsius;

  const WeatherCard({
    super.key,
    required this.weather,
    required this.useCelsius,
  });

  @override
  Widget build(BuildContext context) {
    final current = weather.current;

    final double temp =
        useCelsius ? current.temp : (current.temp * 9 / 5 + 32);

    // 🌙 Day / Night aware contrast
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final isNight =
        now < current.sunrise || now > current.sunset;

    final textColor = isNight ? Colors.white : Colors.black87;
    final subTextColor =
        isNight ? Colors.white70 : Colors.grey[700]!;

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isNight
                ? Colors.black.withOpacity(0.35)
                : Colors.white.withOpacity(0.85),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.25),
                blurRadius: 30,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 🌡 Temperature
              Text(
                '${temp.round()}°',
                style: GoogleFonts.poppins(
                  fontSize: 52,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),

              const SizedBox(height: 6),

              // ☁ Description
              Text(
                current.description.isNotEmpty
                    ? current.description
                    : '—',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  color: subTextColor,
                ),
              ),

              const SizedBox(height: 12),

              // 🌤 Icon
              if (current.icon.isNotEmpty)
                Image.network(
                  iconUrl(current.icon),
                  height: 60,
                  errorBuilder: (_, __, ___) =>
                      Icon(Icons.wb_sunny,
                          size: 48, color: textColor),
                )
              else
                Icon(Icons.wb_sunny,
                    size: 48, color: textColor),

              const SizedBox(height: 16),

              // 🌅 Sunrise / Sunset
              Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceEvenly,
                children: [
                  _info(
                    'Sunrise',
                    formatTimeFromUnix(current.sunrise),
                    textColor,
                    subTextColor,
                  ),
                  _info(
                    'Sunset',
                    formatTimeFromUnix(current.sunset),
                    textColor,
                    subTextColor,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _info(
    String label,
    String value,
    Color textColor,
    Color subTextColor,
  ) {
    return Column(
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: subTextColor,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: textColor,
          ),
        ),
      ],
    );
  }
}
