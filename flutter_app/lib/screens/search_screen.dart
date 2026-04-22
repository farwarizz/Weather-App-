import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/weather_service.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _loading = false;
  String? _error;

  /// 🌍 Static popular cities (real apps do this)
  final List<String> _popularCities = const [
    'Karachi',
    'Lahore',
    'Islamabad',
    'Rawalpindi',
    'London',
    'New York',
    'Tokyo',
  ];

  /// 🕘 Session-based recent searches
  final List<String> _recentSearches = [];

  Future<void> _search(String city) async {
    if (city.trim().isEmpty) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await WeatherService.fetchWeatherByCity(city);

      if (!_recentSearches.contains(city)) {
        _recentSearches.insert(0, city);
      }

      if (!mounted) return;
      Navigator.pop(context, city);
    } catch (_) {
      setState(() {
        _loading = false;
        _error = 'City not found. Please try again.';
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      /// 🧭 AppBar with back button (FIXED)
      appBar: AppBar(
        title: const Text('Search City'),
        leading: const BackButton(),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),

      extendBodyBehindAppBar: true,

      body: Stack(
        children: [
          /// 🌈 Soft gradient background
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFFB5EAEA),
                    Color(0xFFFFE29F),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),

          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.85),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.15),
                              blurRadius: 30,
                              offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        child: ListView(
                          shrinkWrap: true,
                          children: [
                            /// 🔍 Search field
                            TextField(
                              controller: _controller,
                              autofocus: true,
                              textInputAction: TextInputAction.search,
                              onSubmitted: _search,
                              decoration: InputDecoration(
                                hintText: 'Enter city name',
                                prefixIcon:
                                    const Icon(Icons.location_city),
                                border: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.circular(14),
                                ),
                              ),
                            ),

                            const SizedBox(height: 16),

                            /// 🔘 Search button
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _loading
                                    ? null
                                    : () => _search(_controller.text),
                                style: ElevatedButton.styleFrom(
                                  padding:
                                      const EdgeInsets.symmetric(
                                          vertical: 14),
                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(14),
                                  ),
                                ),
                                child: _loading
                                    ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child:
                                            CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Text('Search'),
                              ),
                            ),

                            /// ❌ Error message
                            if (_error != null) ...[
                              const SizedBox(height: 12),
                              Text(
                                _error!,
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: Colors.redAccent,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],

                            const SizedBox(height: 24),

                            /// ⭐ Popular cities
                            Text(
                              'Popular Cities',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),

                            const SizedBox(height: 8),

                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: _popularCities.map((city) {
                                return ActionChip(
                                  label: Text(city),
                                  onPressed: () => _search(city),
                                );
                              }).toList(),
                            ),

                            /// 🕘 Recent searches
                            if (_recentSearches.isNotEmpty) ...[
                              const SizedBox(height: 24),
                              Text(
                                'Recent Searches',
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Column(
                                children: _recentSearches.map((city) {
                                  return ListTile(
                                    leading:
                                        const Icon(Icons.history),
                                    title: Text(city),
                                    onTap: () => _search(city),
                                  );
                                }).toList(),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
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
