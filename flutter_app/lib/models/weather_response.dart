class WeatherResponse {
  final String cityName;
  final CurrentWeather current;
  final List<HourlyWeather> hourly;
  final List<DailyWeather> daily;
  final List<WeatherAlert> alerts;

  WeatherResponse({
    required this.cityName,
    required this.current,
    required this.hourly,
    required this.daily,
    required this.alerts,
  });

  factory WeatherResponse.fromJson(String city, Map<String, dynamic> json) {
    return WeatherResponse(
      cityName: city,
      current: CurrentWeather.fromJson(
        json['current'] as Map<String, dynamic>? ?? {},
      ),
      hourly: (json['hourly'] as List<dynamic>? ?? [])
          .map((e) => HourlyWeather.fromJson(e as Map<String, dynamic>))
          .toList(),
      daily: (json['daily'] as List<dynamic>? ?? [])
          .map((e) => DailyWeather.fromJson(e as Map<String, dynamic>))
          .toList(),
      alerts: (json['alerts'] as List<dynamic>? ?? [])
          .map((e) => WeatherAlert.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class CurrentWeather {
  final int dt;
  final double temp;
  final String description;
  final String icon;
  final int weatherId;
  final int sunrise;
  final int sunset;

  CurrentWeather({
    required this.dt,
    required this.temp,
    required this.description,
    required this.icon,
    required this.weatherId,
    required this.sunrise,
    required this.sunset,
  });

  factory CurrentWeather.fromJson(Map<String, dynamic> json) {
  final w = json['weather'][0];

  return CurrentWeather(
    dt: json['dt'],
    temp: (json['main']['temp'] as num).toDouble(), // ✅ FIX
    description: w['description'],
    icon: w['icon'],
    weatherId: w['id'],
    sunrise: json['sys']['sunrise'],
    sunset: json['sys']['sunset'],
  );
}
}

class HourlyWeather {
  final int dt;
  final double temp;
  final String icon;
  final double pop;

  HourlyWeather({
    required this.dt,
    required this.temp,
    required this.icon,
    required this.pop,
  });

  factory HourlyWeather.fromJson(Map<String, dynamic> json) {
    final weatherList = json['weather'] as List<dynamic>?;
    final w = (weatherList != null && weatherList.isNotEmpty)
        ? weatherList.first as Map<String, dynamic>
        : <String, dynamic>{};

    return HourlyWeather(
      dt: (json['dt'] as num?)?.toInt() ?? 0,
      temp: (json['temp'] as num?)?.toDouble() ?? 0.0,
      icon: (w['icon'] as String?) ?? '01d',
      pop: (json['pop'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class DailyWeather {
  final int dt;
  final double min;
  final double max;
  final String icon;
  final String description;

  DailyWeather({
    required this.dt,
    required this.min,
    required this.max,
    required this.icon,
    required this.description,
  });

  factory DailyWeather.fromJson(Map<String, dynamic> json) {
    final temp = json['temp'] as Map<String, dynamic>? ?? {};
    final weatherList = json['weather'] as List<dynamic>?;
    final w = (weatherList != null && weatherList.isNotEmpty)
        ? weatherList.first as Map<String, dynamic>
        : <String, dynamic>{};

    return DailyWeather(
      dt: (json['dt'] as num?)?.toInt() ?? 0,
      min: (temp['min'] as num?)?.toDouble() ?? 0.0,
      max: (temp['max'] as num?)?.toDouble() ?? 0.0,
      icon: (w['icon'] as String?) ?? '01d',
      description: (w['description'] as String?) ?? '',
    );
  }
}

class WeatherAlert {
  final String event;

  WeatherAlert({required this.event});

  factory WeatherAlert.fromJson(Map<String, dynamic> json) {
    return WeatherAlert(
      event: (json['event'] as String?) ?? '',
    );
  }
}
