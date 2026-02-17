import 'package:flutter/material.dart';
import '../../services/weather_service.dart';
import 'daily_forecast_table.dart';

class UlosWamatsiku7Tab extends StatefulWidget {
  const UlosWamatsiku7Tab({super.key});

  @override
  State<UlosWamatsiku7Tab> createState() => _UlosWamatsiku7TabState();
}

class _UlosWamatsiku7TabState extends State<UlosWamatsiku7Tab> {
  final WeatherService weatherService = WeatherService();
  final TextEditingController _districtController = TextEditingController();

  Map<String, dynamic>? forecastData;
  bool isLoading = false;
  String? expandedDate; // track which date is expanded

  // ===================== Helper: Sort Dates Chronologically =====================
  List<String> getSortedDates(List<String> dates) {
    dates.sort((a, b) {
      DateTime? dateA = parseDateString(a);
      DateTime? dateB = parseDateString(b);
      if (dateA == null || dateB == null) return 0;
      return dateA.compareTo(dateB);
    });
    return dates;
  }

  DateTime? parseDateString(String dateStr) {
    // Example: "Friday 13 February"
    try {
      final parts = dateStr.split(' ');
      if (parts.length < 3) return null;

      final day = int.parse(parts[1]);
      final monthName = parts[2];

      final months = {
        'January': 1,
        'February': 2,
        'March': 3,
        'April': 4,
        'May': 5,
        'June': 6,
        'July': 7,
        'August': 8,
        'September': 9,
        'October': 10,
        'November': 11,
        'December': 12
      };

      final month = months[monthName] ?? 1;
      final now = DateTime.now();
      final year = now.year;

      return DateTime(year, month, day);
    } catch (_) {
      return null;
    }
  }

Future<void> _loadForecast() async {
  if (_districtController.text.trim().isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Please enter a district')),
    );
    return;
  }

  setState(() {
    isLoading = true;        // show loading spinner
    forecastData = null;
    expandedDate = null;
  });

  try {
    final data = await weatherService.getForecast(_districtController.text.trim());
    setState(() {
      forecastData = data;
    });
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Error fetching data')),
    );
  } finally {
    setState(() {
      isLoading = false;      // hide spinner when done
    });
  }
}

  @override
  Widget build(BuildContext context) {
    final dates = forecastData != null
        ? getSortedDates(weatherService.getForecastDates(forecastData!))
        : [];

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            // ======= Search Row =======
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _districtController,
                    decoration: const InputDecoration(
                      labelText: 'Enter District',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _loadForecast,
                  child: const Text('Search'),
                )
              ],
            ),
            const SizedBox(height: 12),

            // ======= Loading / No data =======
            if (isLoading)
              const Center(child: CircularProgressIndicator())
            else if (forecastData == null)
              const SizedBox.shrink()
            else
              // ======= Dates List =======
              Expanded(
                child: ListView.builder(
                  itemCount: dates.length,
                  itemBuilder: (context, index) {
                    final date = dates[index];
                    final hours = weatherService.getHoursForDate(forecastData!, date);
                    final isExpanded = expandedDate == date;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Day button
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isExpanded
                                ? Colors.green.shade700
                                : Colors.green.shade500,
                          ),
                          onPressed: () {
                            setState(() {
                              // toggle expanded/collapsed
                              expandedDate = isExpanded ? null : date;
                            });
                          },
                          child: Text(
                            date,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(height: 6),

                        // Show table only if expanded
                        if (isExpanded)
                          DailyForecastTable(date: date, hours: hours),
                        const SizedBox(height: 12),
                      ],
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
