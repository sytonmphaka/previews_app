import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class UlosiWamiyeziTab extends StatefulWidget {
  const UlosiWamiyeziTab({super.key});

  @override
  State<UlosiWamiyeziTab> createState() => _UlosiWamiyeziTabState();
}

class _UlosiWamiyeziTabState extends State<UlosiWamiyeziTab> {
  final TextEditingController _districtController = TextEditingController();

  bool isLoading = false;
  String forecastText = "";

  final String apiBaseUrl = "http://127.0.0.1:8000";

  Future<void> getSeasonForecast() async {
    if (_districtController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter district name")),
      );
      return;
    }

    setState(() {
      isLoading = true;
      forecastText = "";
    });

    try {
      final district = _districtController.text.trim();

      final uri = Uri.parse(
          "$apiBaseUrl/api/season-forecast?district=$district");

      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = jsonDecode(response.body);

        if (jsonData['status'] == 'success') {
          String forecast = jsonData['forecast'] ?? '';

          // Clean formatting
          forecast = forecast.replaceAll('**', '');
          forecast = forecast.replaceAll(RegExp(r'\n+'), '\n\n');

          setState(() {
            forecastText = forecast;
          });
        } else {
          forecastText = "No forecast available";
        }
      } else {
        forecastText = "Server error";
      }
    } catch (e) {
      forecastText = "Offline or connection failed";
    }

    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [

          /// SEARCH BAR
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _districtController,
                  decoration: const InputDecoration(
                    labelText: "Enter District",
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: getSeasonForecast,
                child: const Text("Search"),
              )
            ],
          ),

          const SizedBox(height: 15),

          /// LOADING
          if (isLoading)
            const Center(child: CircularProgressIndicator())

          /// RESULT
          else if (forecastText.isEmpty)
            const Text("Search district to see seasonal forecast")

          else
            Expanded(
              child: SingleChildScrollView(
                child: Card(
                  elevation: 3,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      forecastText,
                      style: const TextStyle(fontSize: 16),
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
