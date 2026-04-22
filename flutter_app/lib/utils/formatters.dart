import 'package:intl/intl.dart';

/// Formats a UNIX timestamp (seconds) into readable time (e.g. 5:00 AM)
String formatTimeFromUnix(int unix) {
  final dt = DateTime.fromMillisecondsSinceEpoch(unix * 1000);
  return DateFormat('h:mm a').format(dt);
}

/// Formats a UNIX timestamp into weekday (e.g. Mon, Tue)
String formatDayFromUnix(int unix) {
  final dt = DateTime.fromMillisecondsSinceEpoch(unix * 1000);
  return DateFormat('EEE').format(dt);
}

/// Builds OpenWeather icon URL
String iconUrl(String icon) {
  return 'https://openweathermap.org/img/wn/$icon@2x.png';
}
