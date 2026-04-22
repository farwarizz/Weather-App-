import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/weather_response.dart';
import '../utils/formatters.dart';

class ForecastScreen extends StatelessWidget {
  final WeatherResponse weather;
  final bool useCelsius;

  const ForecastScreen({
    super.key,
    required this.weather,
    required this.useCelsius,
  });

  @override
  Widget build(BuildContext context) {
    final daily = weather.daily.take(7).toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('7-Day Forecast'),
        backgroundColor: Colors.black.withOpacity(0.25),
        elevation: 0,
        centerTitle: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: daily.length,
        itemBuilder: (context, i) {
          final d = daily[i];

          final max = useCelsius ? d.max : (d.max * 9 / 5 + 32);
          final min = useCelsius ? d.min : (d.min * 9 / 5 + 32);

          return _DailyForecastCard(
            day: formatDayFromUnix(d.dt),
            icon: d.icon,
            description: d.description,
            max: max,
            min: min,
          );
        },
      ),
    );
  }
}

/// 🧊 Frosted daily forecast card
class _DailyForecastCard extends StatelessWidget {
  final String day;
  final String icon;
  final String description;
  final double max;
  final double min;

  const _DailyForecastCard({
    required this.day,
    required this.icon,
    required this.description,
    required this.max,
    required this.min,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.85),
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.12),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: [
                // 📅 Day
                SizedBox(
                  width: 70,
                  child: Text(
                    day,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                // 🌤 Icon
                Image.network(
                  iconUrl(icon),
                  height: 36,
                  errorBuilder: (_, __, ___) =>
                      const Icon(Icons.cloud, size: 30),
                ),

                const SizedBox(width: 12),

                // ☁ Description
                Expanded(
                  child: Text(
                    description.isNotEmpty ? description : '—',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: Colors.black87,
                    ),
                  ),
                ),

                // 🌡 Temps
                Text(
                  '${max.round()}° / ${min.round()}°',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
