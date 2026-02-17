import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class MedCropPage extends StatefulWidget {
  const MedCropPage({super.key});

  @override
  State<MedCropPage> createState() => _MedCropPageState();
}

class _MedCropPageState extends State<MedCropPage> {
  final TextEditingController _queryCtrl = TextEditingController();
  String searchType = 'plant';
  bool loading = false;

  // ------------------ API CALL ------------------
  Future<void> _search() async {
    final query = _queryCtrl.text.trim();
    if (query.isEmpty) return;

    setState(() => loading = true);

    try {
      final uri = Uri.parse(
        'http://127.0.0.1:8000/api/medic?query=${Uri.encodeComponent(query)}&search_type=$searchType',
      );

      final res = await http.get(uri);

      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);

        // Handle both list or map with 'results'
        List results;
        if (decoded is List) {
          results = decoded;
        } else if (decoded is Map && decoded.containsKey('results')) {
          results = decoded['results'];
        } else {
          results = [];
        }

        _showResultsModal(results);
      } else {
        _showResultsModal([]);
      }
    } catch (e) {
      print("Error fetching data: $e");
      _showResultsModal([]);
    }

    setState(() => loading = false);
  }

  // ------------------ SHOW MODAL ------------------
  void _showResultsModal(List results) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.9,
          minChildSize: 0.3,
          maxChildSize: 0.95,
          builder: (_, controller) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: results.isEmpty
                  ? const Center(
                      child: Text(
                        'No results found',
                        style: TextStyle(fontSize: 16),
                      ),
                    )
                  : ListView.builder(
                      controller: controller,
                      itemCount: results.length,
                      itemBuilder: (_, i) {
                        final item = results[i];
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          elevation: 3,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "${item['name']} (${item['scientific_name']})",
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                if (item['edibility_rating'] != null)
                                  Text(
                                    "Edibility: ${item['edibility_rating']}/3 — ${item['edibility_description']}",
                                  ),
                                if (item['edible_parts'] != null && item['edible_parts'] != "")
                                  Text("Edible parts: ${item['edible_parts']}"),
                                if (item['edible_uses'] != null && item['edible_uses'] != "")
                                  Text("Uses: ${item['edible_uses']}"),
                                if (item['medicinal_rating'] != null)
                                  Text(
                                    "Medicinal: ${item['medicinal_rating']}/3 — ${item['medicinal_description']}",
                                  ),
                                if (item['medicinal_properties'] != null && item['medicinal_properties'] != "")
                                  Text("Medicinal properties: ${item['medicinal_properties']}"),
                                if (item['other_uses'] != null && item['other_uses'] != "")
                                  Text("Other uses: ${item['other_uses']}"),
                                if (item['care'] != null && item['care'] != "")
                                  Text("Care requirements: ${item['care']}"),
                                if (item['propagation'] != null && item['propagation'] != "")
                                  Text("Propagation: ${item['propagation']}"),
                                if (item['illness_search'] != null)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      "Illness info (${item['illness_search']['illness']}): ${item['illness_search']['description']}",
                                    ),
                                  ),
                                const SizedBox(height: 8),
                                if (item['source_url'] != null)
                                  InkWell(
                                    onTap: () {
                                      // URL launcher can be added here
                                    },
                                    child: Text(
                                      "More info",
                                      style: TextStyle(
                                        color: Colors.green.shade700,
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            );
          },
        );
      },
    );
  }

  // ------------------ BUILD UI ------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green.shade700,
        centerTitle: true,
        title: const Text(
          'Mulangizi pa Phone',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Medicinal Crops',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Search plants or illnesses to learn their traditional medicinal uses.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: _queryCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Plant name or illness',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    value: searchType,
                    items: const [
                      DropdownMenuItem(value: 'plant', child: Text('Plant Name')),
                      DropdownMenuItem(value: 'illness', child: Text('Illness / Condition')),
                    ],
                    onChanged: (v) => setState(() => searchType = v!),
                    decoration: const InputDecoration(
                      labelText: 'Search type',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: loading ? null : _search,
                      icon: const Icon(Icons.search),
                      label: Text(
                        loading ? 'Searching...' : 'Search',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
