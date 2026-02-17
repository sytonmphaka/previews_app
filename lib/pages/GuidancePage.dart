import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class GuidancePage extends StatefulWidget {
  const GuidancePage({super.key});

  @override
  State<GuidancePage> createState() => _GuidancePageState();
}

class _GuidancePageState extends State<GuidancePage> {
  final TextEditingController cropController = TextEditingController();
  final TextEditingController districtController = TextEditingController();

  String? cropResult;
  String? districtResult;
  bool showDistrictInput = false;

  String cropName = '';
  String districtName = '';

  bool loadingCrop = false;
  bool loadingDistrict = false;
  bool loadingAdvice = false;

  // ------------------ API CALLS ------------------

  Future<void> fetchCrop() async {
    final crop = cropController.text.trim();
    if (crop.isEmpty) return;

    setState(() {
      loadingCrop = true;
      cropResult = null;
      districtResult = null;
      showDistrictInput = false;
    });

    try {
      final uri = Uri.parse(
          'http://127.0.0.1:8000/api/crop-summary?name=$crop');
      final response = await http.get(uri);
      if (response.statusCode == 200) {
        final body = response.body;

        // Clean extra quotes if any
        String cleaned = body.replaceAll(RegExp(r'^"|"$'), '').trim();

        setState(() {
          cropResult = cleaned;
          cropName = crop;
          showDistrictInput = true;
        });
      } else {
        setState(() {
          cropResult = "Crop not found or API error";
        });
      }
    } catch (e) {
      setState(() {
        cropResult = "Error fetching crop info";
      });
    }

    setState(() {
      loadingCrop = false;
    });
  }

  Future<void> fetchDistrict() async {
    final district = districtController.text.trim();
    if (district.isEmpty) return;

    setState(() {
      loadingDistrict = true;
      districtResult = null;
    });

    try {
      final uri = Uri.parse(
          'http://127.0.0.1:8000/api/season-forecast?district=$district');
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = jsonDecode(response.body);

        if (jsonData['status'] == 'success') {
          String forecast = jsonData['forecast'] ?? '';
          // Clean forecast: remove extra **, \n etc.
          forecast = forecast.replaceAll('**', '');
          forecast = forecast.replaceAll(RegExp(r'\n+'), '\n\n');

          setState(() {
            districtResult = forecast;
            districtName = district;
          });
        } else {
          setState(() {
            districtResult = "Forecast not available";
          });
        }
      } else {
        setState(() {
          districtResult = "API error fetching forecast";
        });
      }
    } catch (e) {
      setState(() {
        districtResult = "Error fetching forecast";
      });
    }

    setState(() {
      loadingDistrict = false;
    });
  }

  Future<void> getAdvice() async {
    if (cropName.isEmpty || districtName.isEmpty) return;

    setState(() {
      loadingAdvice = true;
    });

    try {
      final uri = Uri.parse(
          'http://127.0.0.1:8000/advise?crop=$cropName&district=$districtName');
      final response = await http.get(uri);

      String adviceText = '';
      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = jsonDecode(response.body);
        adviceText = jsonData['advice'] ?? '';
        // Clean \n and extra spaces
        adviceText = adviceText.replaceAll(RegExp(r'\n+'), '\n\n');
      } else {
        adviceText = "API error fetching advice";
      }

      // Show modal
      if (adviceText.isNotEmpty) {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.white,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          builder: (context) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.85,
              padding: const EdgeInsets.all(16),
              child: SingleChildScrollView(
                child: Text(
                  adviceText,
                  style: const TextStyle(fontSize: 16, height: 1.5),
                ),
              ),
            );
          },
        );
      }
    } catch (e) {
      print("Error: $e");
    }

    setState(() {
      loadingAdvice = false;
    });
  }

  // ------------------ UI ------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mulangizi pa Phone'),
        backgroundColor: Colors.green.shade700,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              "Know the crop requirement and your district season forecast here",
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),

            // Crop Input
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: cropController,
                    decoration: const InputDecoration(
                      labelText: 'Enter Crop Name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: loadingCrop ? null : fetchCrop,
                  icon: loadingCrop
                      ? const CircularProgressIndicator()
                      : const Icon(Icons.search),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Crop result
            if (cropResult != null)
              Container(
                padding: const EdgeInsets.all(12),
                color: Colors.green.shade50,
                child: Text(cropResult!),
              ),
            const SizedBox(height: 12),

            // District input
            if (showDistrictInput)
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: districtController,
                      decoration: const InputDecoration(
                        labelText: 'Enter District Name',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: loadingDistrict ? null : fetchDistrict,
                    icon: loadingDistrict
                        ? const CircularProgressIndicator()
                        : const Icon(Icons.search),
                  ),
                ],
              ),
            const SizedBox(height: 12),

            // District result
            if (districtResult != null)
              Container(
                padding: const EdgeInsets.all(12),
                color: Colors.green.shade50,
                child: Text(districtResult!),
              ),

            const SizedBox(height: 20),

            // Get Recommendations button
            if (districtResult != null)
              ElevatedButton.icon(
                onPressed: loadingAdvice ? null : getAdvice,
                icon: const Icon(Icons.check),
                label: loadingAdvice
                    ? const CircularProgressIndicator(
                        color: Colors.white,
                      )
                    : const Text('Get Recommendations'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade700,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
