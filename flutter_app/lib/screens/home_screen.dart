import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/weather_response.dart';
import '../services/weather_service.dart';
import '../services/location_service.dart';
import '../utils/formatters.dart';
import '../widgets/weather_card.dart';
import '../widgets/animated_background.dart';
import 'forecast_screen.dart';
import 'search_screen.dart';
import 'settings_screen.dart';


class HomeScreen extends StatefulWidget {
  final String initialCity;
  final bool themeValue;
  final void Function(bool) onThemeToggle;

  const HomeScreen({
    super.key,
    required this.initialCity,
    required this.themeValue,
    required this.onThemeToggle,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  WeatherResponse? _weather;
  bool _loading = true;
  String? _error;
  bool _useCelsius = true;
  late String _city;

  @override
  void initState() {
    super.initState();
    _city = widget.initialCity;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initWeather();
    });
  }

  /// 🌍 AUTO location on start
  Future<void> _initWeather() async {
    try {
      final position = await LocationService.getCurrentLocation();

      if (position != null) {
        final data = await WeatherService.fetchWeatherByLocation(
          lat: position.latitude,
          lon: position.longitude,
        );

        setState(() {
          _weather = data;
          _city = data.cityName;
          _loading = false;
        });
        return;
      }
    } catch (_) {}

    _fetchWeather(_city);
  }

  Future<void> _fetchWeather(String city) async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final data = await WeatherService.fetchWeatherByCity(city);
      setState(() {
        _weather = data;
        _city = data.cityName;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  Future<void> _openSearch() async {
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const SearchScreen()),
    );

    if (result != null && result.isNotEmpty) {
      _fetchWeather(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final nowUnix = DateTime.now().millisecondsSinceEpoch ~/ 1000;

    final isNight = _weather != null &&
        (nowUnix < _weather!.current.sunrise ||
            nowUnix > _weather!.current.sunset);

    final hourly24 = _weather == null
        ? <dynamic>[]
        : _weather!.hourly.where((h) {
            final diff = h.dt - nowUnix;
            return diff >= 0 && diff <= 24 * 60 * 60;
          }).toList();

    return Scaffold(
      body: Stack(
        children: [
          if (_weather != null)
            Positioned.fill(
              child: AnimatedBackground(
                weatherId: _weather!.current.weatherId,
                isNight: isNight,
                enabled: true,
                reduceMotion: false,
              ),
            ),

          Positioned.fill(
            child: Container(
              color: isNight
                  ? Colors.black.withOpacity(0.25)
                  : Colors.transparent,
            ),
          ),

          SafeArea(
            child: RefreshIndicator(
              onRefresh: () => _fetchWeather(_city),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 900),
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      /// 🧊 Glass Top Bar
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: BackdropFilter(
                          filter:
                              ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: isNight
                                  ? Colors.black.withOpacity(0.35)
                                  : Colors.white.withOpacity(0.6),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _weather?.cityName ?? _city,
                                  style: GoogleFonts.poppins(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.search,
                                          color: Colors.white),
                                      onPressed: _openSearch,
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.settings,
                                          color: Colors.white),
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                SettingsScreen(
                                              useCelsius: _useCelsius,
                                              onUnitToggle: () =>
                                                  setState(() =>
                                                      _useCelsius =
                                                          !_useCelsius),
                                              themeValue:
                                                  widget.themeValue,
                                              onThemeToggle:
                                                  widget.onThemeToggle,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      if (_loading)
                        const Center(child: CircularProgressIndicator())
                      else if (_error != null)
                        Text(_error!,
                            style:
                                const TextStyle(color: Colors.red))
                      else if (_weather != null) ...[
                        /// 🌡 MAIN WEATHER CARD (DISPLAY ONLY)
                        WeatherCard(
                          weather: _weather!,
                          useCelsius: _useCelsius,
                        ),

                        const SizedBox(height: 14),

                        /// 📅 EXPLICIT 7-DAY FORECAST BUTTON
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ForecastScreen(
                                  weather: _weather!,
                                  useCelsius: _useCelsius,
                                ),
                              ),
                            );
                          },
                          child: Row(
                            mainAxisAlignment:
                                MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.calendar_month),
                              const SizedBox(width: 8),
                              Text(
                                '7-Day Forecast',
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        /// ⏰ NEXT 24 HOURS (RESTORED)
                        if (hourly24.isNotEmpty) ...[
                          Text(
                            'Next 24 Hours',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            height: 110,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              physics:
                                  const BouncingScrollPhysics(),
                              itemCount: hourly24.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: 10),
                              itemBuilder: (_, i) {
                                final h = hourly24[i];
                                final temp = _useCelsius
                                    ? h.temp
                                    : (h.temp * 9 / 5 + 32);

                                return Container(
                                  width: 82,
                                  padding:
                                      const EdgeInsets.symmetric(
                                          vertical: 10,
                                          horizontal: 8),
                                  decoration: BoxDecoration(
                                    color:
                                        Colors.white.withOpacity(0.9),
                                    borderRadius:
                                        BorderRadius.circular(16),
                                  ),
                                  child: Column(
                                    mainAxisAlignment:
                                        MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        formatTimeFromUnix(h.dt),
                                        style: GoogleFonts.poppins(
                                          fontSize: 12,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Image.network(
                                        iconUrl(h.icon),
                                        height: 32,
                                        errorBuilder:
                                            (_, __, ___) =>
                                                const Icon(
                                                    Icons.cloud,
                                                    size: 28),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        '${temp.round()}°',
                                        style: GoogleFonts.poppins(
                                          fontWeight:
                                              FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
