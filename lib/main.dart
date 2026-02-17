import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'pages/weekly_summary_modal.dart';
import 'dart:async';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import 'pages/identify_crop_page.dart';
import 'pages/guidance_page.dart';
import 'pages/medcrop_page.dart';
import 'pages/community_page.dart';
import 'pages/notepad_page.dart';
import 'pages/add_note_page.dart';

import 'pages/panel_pages/settings_page.dart';
import 'pages/panel_pages/themes_page.dart';
import 'pages/panel_pages/malonda_page.dart';
import 'pages/panel_pages/zanyengo_page.dart';
import 'pages/panel_pages/zaulimi_page.dart';
import 'pages/panel_pages/help_page.dart';
import 'pages/panel_pages/about_page.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox('settingsBox');
  await Hive.openBox('forecastBox');
  await Hive.openBox('notesBox');

  runApp(const MulangiziApp());
}

class MulangiziApp extends StatelessWidget {
  const MulangiziApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MULANGIZI PA PHONE',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.green,
        scaffoldBackgroundColor: Colors.grey.shade100,
      ),
      home: const HomePage(),
      routes: {
        '/notepad': (context) => const NotepadPage(),
        '/addNote': (context) => const AddNotePage(),
      },
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

// Panel visibility
bool _showLeftPanel = false;
bool _showRightPanel = false;

class _HomePageState extends State<HomePage> {
  String district = 'Zomba';
  String temp = '--';
  String minTemp = '--';
  String rainfall = '--';
  final TextEditingController _controller = TextEditingController();
  Timer? _autoTimer;
  int _lastHour = -1;

  @override
  void initState() {
    super.initState();
    _initDistrictAndStartTimer();
    _printAllCachedForecasts();
  }

  Future<void> _initDistrictAndStartTimer() async {
    final savedDistrict = await _loadDistrict();
    if (savedDistrict != null && savedDistrict.isNotEmpty) {
      district = _capitalize(savedDistrict);
    }

    fetchForecast(district);
    _lastHour = _currentHour();

    _autoTimer = Timer.periodic(const Duration(minutes: 1), (_) async {
      final nowHour = _currentHour();
      if (nowHour != _lastHour) {
        _lastHour = nowHour;
        final currentDistrict = _loadDistrict() ?? district;
        fetchForecast(currentDistrict);
      }
    });
  }

  int _currentHour() => DateTime.now().toUtc().add(const Duration(hours: 2)).hour;

  @override
  void dispose() {
    _autoTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  String _capitalize(String text) => text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

  Future<void> _saveDistrict(String dist) async {
    final box = Hive.box('settingsBox');
    await box.put('activeDistrict', dist.toLowerCase());
  }

  String? _loadDistrict() => Hive.box('settingsBox').get('activeDistrict');

  // ==================== FORECAST ====================
  Future<void> fetchForecast(String dist) async {
    final box = Hive.box('forecastBox');
    try {
      final uri = Uri.parse('http://127.0.0.1:8000/daily-forecast/$dist');
      final response = await http.get(uri);
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        await _saveForecastToHive(decoded);
        _applyForecastFromHive(dist);
        return;
      }
    } catch (e) {
      print('❌ API ERROR: $e');
    }

    if (box.containsKey(dist.toLowerCase())) {
      _applyForecastFromHive(dist);
    }
  }

  Future<void> _saveForecastToHive(Map<String, dynamic> json) async {
    final box = Hive.box('forecastBox');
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

    await box.put(district, {
      'district': district,
      'fetchedAt': DateTime.now().toIso8601String(),
      'hours': hoursMap,
    });
  }

  void _applyForecastFromHive(String dist) {
    final forecastBox = Hive.box('forecastBox');
    final districtData = forecastBox.get(dist.toLowerCase());
    if (districtData == null) return;

    Map<String, dynamic> daysMap = Map<String, dynamic>.from(districtData['hours']);
    List<String> sortedDates = daysMap.keys.toList()..sort();

    DateTime now = DateTime.now();
    String selectedDateKey = '';
    int nextHour = -1;

    for (String dateKey in sortedDates) {
      Map<String, dynamic> hoursMap = Map<String, dynamic>.from(daysMap[dateKey]);
      List<int> sortedHours = hoursMap.keys.map(int.parse).toList()..sort();
      int? upcomingHour = sortedHours.firstWhere((h) => h > now.hour, orElse: () => -1);
      if (upcomingHour != -1) {
        selectedDateKey = dateKey;
        nextHour = upcomingHour;
        break;
      }
    }

    if (selectedDateKey.isEmpty) {
      for (String dateKey in sortedDates) {
        Map<String, dynamic> hoursMap = Map<String, dynamic>.from(daysMap[dateKey]);
        List<int> sortedHours = hoursMap.keys.map(int.parse).toList()..sort();
        if (sortedHours.isNotEmpty) {
          selectedDateKey = dateKey;
          nextHour = sortedHours.first;
          break;
        }
      }
    }

    final selected = selectedDateKey.isNotEmpty && nextHour != -1
        ? Map<String, dynamic>.from(daysMap[selectedDateKey][nextHour.toString()])
        : null;

    setState(() {
      district = _capitalize(dist);
      temp = selected?['Max Temp']?.toString() ?? '--';
      minTemp = selected?['Min Temp']?.toString() ?? '--';
      rainfall = selected?['Rainfall']?.toString() ?? '--';
    });
  }

  void _printAllCachedForecasts() {
    final forecastBox = Hive.box('forecastBox');
    if (forecastBox.isEmpty) {
      print('📦 No cached forecasts yet.');
      return;
    }
    for (var key in forecastBox.keys) {
      final districtData = forecastBox.get(key);
      print('--- District: $key ---');
      print('Fetched at: ${districtData['fetchedAt']}');
      print('Available days: ${districtData['hours'].keys.toList()}');
    }
  }

  // ------------------- WEEKLY SUMMARY -------------------
  void fetchWeeklySummary(String district) {
    final forecastBox = Hive.box('forecastBox');
    final cached = forecastBox.get(district.toLowerCase());

    if (cached == null || cached['hours'] == null) {
      _showWeeklySummaryModal(['No cached forecast found for $district.\nPlease connect once to fetch data.'], district);
      return;
    }

    final Map<String, dynamic> days = Map<String, dynamic>.from(cached['hours']);
    final List<String> summaryLines = [];

    final Map<String, List<int>> timeBlocks = {
      "Early morning": List.generate(6, (i) => i),
      "Morning": List.generate(6, (i) => i + 6),
      "Noon": List.generate(3, (i) => i + 12),
      "Afternoon": List.generate(3, (i) => i + 15),
      "Evening": List.generate(3, (i) => i + 18),
      "Night": List.generate(3, (i) => i + 21),
    };

    double parseTemperature(String tempStr) {
      try {
        return double.parse(tempStr.replaceAll("°C", "").trim());
      } catch (_) {
        return 0.0;
      }
    }

    double parseRainfall(String rainStr) {
      try {
        return double.parse(rainStr.replaceAll("mm", "").trim());
      } catch (_) {
        return 0.0;
      }
    }

    double parseWind(String windStr) {
      try {
        return double.parse(windStr.trim());
      } catch (_) {
        return 0.0;
      }
    }

    String tempDescription(double maxTemp, double minTemp) {
      String desc;
      if (maxTemp >= 30) desc = "very hot";
      else if (maxTemp >= 25) desc = "hot";
      else if (maxTemp >= 20) desc = "warm";
      else desc = "cool";
      return "$desc with temperatures from ${minTemp.toStringAsFixed(1)} to ${maxTemp.toStringAsFixed(1)}";
    }

    String rainfallDescription(double totalRain) {
      if (totalRain <= 0.3) return "almost no rainfall, suitable for fieldwork";
      if (totalRain <= 5) return "light rain in some hours, slightly wetting the soil";
      if (totalRain <= 10) return "moderate rain, soil will stay moist";
      return "heavy rain; fields may be waterlogged";
    }

    String windDescription(double maxWind) {
      if (maxWind <= 5) return "very light winds";
      if (maxWind <= 15) return "moderate winds";
      return "strong winds; take precautions";
    }

    days.forEach((date, rawHours) {
      final Map<String, dynamic> hours = Map<String, dynamic>.from(rawHours);
      if (hours.isEmpty) return;

      summaryLines.add('📅 $date');

      timeBlocks.forEach((period, periodHours) {
        final validHours = periodHours.where((h) => hours.containsKey(h.toString())).toList();
        if (validHours.isEmpty) return;

        final tempsMax = <double>[];
        final tempsMin = <double>[];
        final rains = <double>[];
        final winds = <double>[];

        for (final h in validHours) {
          final row = hours[h.toString()];
          if (row == null) continue;
          tempsMax.add(parseTemperature(row['Max Temp'] ?? '0'));
          tempsMin.add(parseTemperature(row['Min Temp'] ?? '0'));
          rains.add(parseRainfall(row['Rainfall'] ?? '0'));
          winds.add(parseWind(row['Wind Speed'] ?? '0'));
        }

        if (tempsMax.isEmpty) return;

        final maxT = tempsMax.reduce((a, b) => a > b ? a : b);
        final minT = tempsMin.reduce((a, b) => a < b ? a : b);
        final rainTotal = rains.fold(0.0, (a, b) => a + b);
        final windMax = winds.reduce((a, b) => a > b ? a : b);

        summaryLines.add(
          '$period: ${tempDescription(maxT, minT)}, ${rainfallDescription(rainTotal)}, ${windDescription(windMax)}.',
        );
      });

      summaryLines.add('');
    });

    _showWeeklySummaryModal(summaryLines, district);
  }

  void _showWeeklySummaryModal(List<String> summary, String district) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => WeeklySummaryModal(district: district, summary: summary),
    );
  }

  Future<void> _showDistrictDialog() async {
    _controller.text = district;
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Set District'),
        content: TextField(
          controller: _controller,
          decoration: const InputDecoration(hintText: 'Enter district name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              final newDistrict = _controller.text.trim();
              if (newDistrict.isNotEmpty) {
                setState(() {
                  district = _capitalize(newDistrict);
                });
                await _saveDistrict(newDistrict);
                fetchForecast(newDistrict);
              }
              Navigator.pop(context);
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
Widget build(BuildContext context) {
  const double header1Height = 60;
  const double header2Height = 50;
  const double footerHeight = 50;

  return Scaffold(
    body: Stack(
      children: [
        // --- BACKGROUND IMAGE ---
        Positioned.fill(
          child: Image.asset('assets/my_image.png', fit: BoxFit.cover),
        ),

        // --- OVERLAY ---
        Positioned.fill(
          child: Container(color: Colors.white.withOpacity(0.2)),
        ),

        // --- RIGHT SIDE PANEL ONLY ---
if (_showRightPanel)
  Positioned(
    top: header1Height + header2Height + 8,
    right: 8,
    child: Material(
      elevation: 6,
      borderRadius: BorderRadius.circular(12),
      child: IntrinsicWidth(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // List of panel items
            ...[
              {'icon': Icons.settings, 'title': 'Settings', 'page': SettingsPage()},
              
              {'icon': Icons.store, 'title': 'Malonda', 'page': MalondaPage()},
              {'icon': Icons.cloud, 'title': 'Zanyengo', 'page': ZanyengoPage()},
              {'icon': Icons.agriculture, 'title': 'Zaulimi', 'page': ZaulimiPage()},
              {'icon': Icons.help, 'title': 'Help', 'page': HelpPage()},
              {'icon': Icons.info, 'title': 'About', 'page': AboutPage()},
            ].map((item) => _panelItem(
                  item['icon'] as IconData,
                  item['title'] as String,
                  () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => item['page'] as Widget));
                  },
                )).toList(),
          ],
        ),
      ),
    ),
  ),



        // --- FIRST HEADER ---
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: header1Height,
          child: Container(
            color: Colors.green.shade700,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pushNamed(context, '/notepad'),
                      icon: const Icon(Icons.note_alt, color: Colors.white),
                      tooltip: 'Farmer Records',
                    ),
                    IconButton(
                      onPressed: _showDistrictDialog,
                      icon: const Icon(Icons.location_on, color: Colors.white),
                      tooltip: 'Set District Location',
                    ),
                  ],
                ),
                const Text(
                  'Mulangizi pa Phone',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold),
                ),
                Row(
                  children: [
                    IconButton(
                        onPressed: () {},
                        icon: const Icon(Icons.download, color: Colors.white)),
                    IconButton(
                        onPressed: () {},
                        icon: const Icon(Icons.notifications, color: Colors.white)),
                  ],
                ),
              ],
            ),
          ),
        ),

        // --- SECOND HEADER (NO MENU BUTTON) ---
        Positioned(
          top: header1Height,
          left: 0,
          right: 0,
          height: header2Height,
          child: Container(
            color: Colors.green.shade600,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildTab('Guidance'),
                      _buildTab('Identify Crop'),
                      _buildTab('Med Crop'),
                      _buildTab('Community'),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.more_vert, color: Colors.white),
                  tooltip: 'More Options',
                  onPressed: () => setState(() {
                    _showRightPanel = !_showRightPanel;
                  }),
                ),
              ],
            ),
          ),
        ),

        // --- MAIN CONTENT ---
        Positioned(
          top: header1Height + header2Height + 8,
          left: 0,
          right: 0,
          bottom: footerHeight,
          child: Center(
            child: Container(
              padding: const EdgeInsets.all(16),
              child: const Text(
                'SMART AGRICULTURE',
                style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.yellow),
              ),
            ),
          ),
        ),

        // --- FORECAST BOX ---
        Positioned(
          top: header1Height + header2Height + 16,
          left: 16,
          child: GestureDetector(
            onTap: () => fetchWeeklySummary(district),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(district,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          decoration: TextDecoration.underline)),
                  const SizedBox(height: 6),
                  Text('Max Temp: $temp'),
                  Text('Min Temp: $minTemp'),
                  Text('Rainfall: $rainfall'),
                ],
              ),
            ),
          ),
        ),

        // --- FOOTER ---
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          height: footerHeight,
          child: Container(
            color: Colors.green.shade700.withOpacity(0.85),
            child: const Center(
              child: Text(
                'Your trusted farming companion 🌱',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}










  Widget _buildTab(String title) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          if (title == 'Identify Crop') {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const IdentifyCropPage()));
          } else if (title == 'Med Crop') {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const MedCropPage()));
          } else if (title == 'Guidance') {
            Navigator.push(context, MaterialPageRoute(builder: (_) => GuidancePage()));
          } else if (title == 'Community') {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const CommunityPage()));
          }
        },
        child: Container(
          height: 36,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
          child: Center(child: Text(title, style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold))),
        ),
      ),
    );
  }


Widget _panelItem(IconData icon, String title, VoidCallback onPressed) {
  return InkWell(
    onTap: () {
      // Close the panels first
      setState(() {
        _showLeftPanel = false;
        _showRightPanel = false;
      });
      // Then navigate
      onPressed();
    },
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20, color: Colors.green),
          const SizedBox(width: 10),
          Text(title, style: const TextStyle(fontSize: 15)),
        ],
      ),
    ),
  );
}

}
