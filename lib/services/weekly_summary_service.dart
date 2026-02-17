import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:hive/hive.dart';

class WeeklySummaryService {
  static const String boxName = 'forecastBox';

  static Future<List<String>> fetchWeeklySummary(String district) async {
    final box = Hive.box(boxName);
    final key = 'weekly_summary_${district.toLowerCase()}';
    try {
      final uri = Uri.parse('http://127.0.0.1:8000/weekly-interpretation/$district');
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final List<String> summaryList = List<String>.from(decoded);
        await box.put(key, summaryList);
        return summaryList;
      }
    } catch (e) {
      debugPrint('❌ API fetch failed: $e');
    }

    // fallback to cached Hive data
    if (box.containsKey(key)) {
      return List<String>.from(box.get(key));
    }

    return ['No summary available for $district.'];
  }

  static List<String> getCachedSummary(String district) {
    final box = Hive.box(boxName);
    final key = 'weekly_summary_${district.toLowerCase()}';
    if (box.containsKey(key)) return List<String>.from(box.get(key));
    return ['No cached summary available for $district.'];
  }
}
