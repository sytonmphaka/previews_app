import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:hive/hive.dart';

class WeatherService {
  final String apiBaseUrl = "http://127.0.0.1:8000";

  final Box forecastBox = Hive.box('forecastBox');

  /// Fetch forecast for a district: return cached if available, otherwise API
Future<Map<String, dynamic>?> getForecast(String district) async {
  final key = district.toLowerCase();

  try {
    // Try online first with a 4-second timeout
    final uri = Uri.parse('$apiBaseUrl/daily-forecast/$district');
    final response = await http.get(uri).timeout(const Duration(seconds: 4));

    if (response.statusCode == 200) {
      final Map<String, dynamic> decoded = jsonDecode(response.body);
      await saveForecastToHive(decoded);
      return Map<String, dynamic>.from(forecastBox.get(key));
    }
  } catch (_) {
    print('⚠️ Online fetch failed, trying cached data...');
  }

  // If online fails, return cached data if available
  if (forecastBox.containsKey(key)) {
    return Map<String, dynamic>.from(forecastBox.get(key));
  }

  return null; // nothing available
}

  /// Save forecast to Hive
  Future<void> saveForecastToHive(Map<String, dynamic> json) async {
    final district = json['district'].toString().toLowerCase();
    final Map<String, Map<String, dynamic>> hoursMap = {};

    for (var day in json['data']) {
      final date = day['date'] ?? 'Unknown';
      hoursMap[date] = {};
      for (var row in day['rows']) {
        final time = row['Time'];
        if (time == null || time == 'All day') continue;
        final hour = int.tryParse(time.split(':')[0]);
        if (hour == null) continue;
        hoursMap[date]![hour.toString()] = row;
      }
    }

    await forecastBox.put(district, {
      'district': district,
      'fetchedAt': DateTime.now().toIso8601String(),
      'hours': hoursMap,
    });
  }

  /// Get list of dates (sorted)
  List<String> getForecastDates(Map<String, dynamic> forecast) {
    final Map<String, dynamic> hours = Map<String, dynamic>.from(forecast['hours']);
    final List<String> sortedDates = hours.keys.toList()..sort();
    return sortedDates;
  }

  /// Get hourly data for a specific date
  Map<String, dynamic> getHoursForDate(Map<String, dynamic> forecast, String date) {
    final Map<String, dynamic> hours = Map<String, dynamic>.from(forecast['hours'][date]);
    return hours;
  }
}
