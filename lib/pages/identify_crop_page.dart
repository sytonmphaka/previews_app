import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class IdentifyCropPage extends StatefulWidget {
  const IdentifyCropPage({super.key});

  @override
  State<IdentifyCropPage> createState() => _IdentifyCropPageState();
}

class _IdentifyCropPageState extends State<IdentifyCropPage> {
  // ===== VALUES SENT TO API =====
  String fertility = 'high';
  String drainage = 'well (dry spells)';
  String texture = 'heavy';

  bool loading = false;
  Map<String, List<String>> results = {};

  // ================= API CALL =================
  Future<void> fetchCrops() async {
    setState(() {
      loading = true;
      results.clear();
    });

    final uri = Uri.parse(
      'http://127.0.0.1:8000/query-crops/'
      '?fertility=${Uri.encodeComponent(fertility)}'
      '&drainage=${Uri.encodeComponent(drainage)}'
      '&texture=${Uri.encodeComponent(texture)}',
    );

    try {
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;

        final Map<String, List<String>> grouped = {};
        decoded.forEach((group, crops) {
          grouped[group] = List<String>.from(crops);
        });

        setState(() => results = grouped);
        _showResultsModal();
      }
    } catch (e) {
      debugPrint('❌ API error: $e');
    } finally {
      setState(() => loading = false);
    }
  }

  // ================= RESULTS MODAL =================
  void _showResultsModal() {
    final sortedGroups = results.keys.toList()
      ..sort((a, b) {
        if (a == 'UNCLASSIFIED') return 1;
        if (b == 'UNCLASSIFIED') return -1;
        return a.compareTo(b);
      });

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      barrierColor: Colors.black54,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return DraggableScrollableSheet(
          initialChildSize: 0.9,
          minChildSize: 0.4,
          maxChildSize: 0.95,
          builder: (context, scrollController) {
            return Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                children: [
                  Container(
                    width: 40,
                    height: 5,
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade400,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const Text(
                    'Recommended Crops',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView(
                      controller: scrollController,
                      children: sortedGroups.map((group) {
                        final crops = results[group]!;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              group,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: group == 'UNCLASSIFIED'
                                    ? Colors.grey
                                    : Colors.green.shade700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            ...crops.map(
                              (c) => Padding(
                                padding: const EdgeInsets.only(
                                    left: 12, bottom: 4),
                                child: Text('• $c'),
                              ),
                            ),
                            const SizedBox(height: 14),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green.shade800,
        centerTitle: true,
        title: const Text(
          'MULANGIZI PA PHONE',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionTitle('1. What is the main color of your soil?'),
            _radio('Black', fertility == 'high',
                () => setState(() => fertility = 'high')),
            _radio('Dark brown', fertility == 'moderate',
                () => setState(() => fertility = 'moderate')),
            _radio('Brown / Red / Pale', fertility == 'low',
                () => setState(() => fertility = 'low')),

            const SizedBox(height: 20),

            _sectionTitle(
                '2. After heavy rain, how long does water stay on your land?'),
            _radio(
              'Less than one day',
              drainage == 'excessive (dry/moderately dry)',
              () => setState(
                  () => drainage = 'excessive (dry/moderately dry)'),
            ),
            _radio(
              'One to two days',
              drainage == 'well (dry spells)',
              () => setState(() => drainage = 'well (dry spells)'),
            ),
            _radio(
              'More than three days',
              drainage == 'poorly (saturated >50% of year)',
              () => setState(
                  () => drainage =
                      'poorly (saturated >50% of year)'),
            ),

            const SizedBox(height: 20),

            _sectionTitle(
                '3. When soil is wet, how does it feel in your hand?'),
            _radio('Sticky and hard', texture == 'heavy',
                () => setState(() => texture = 'heavy')),
            _radio('Soft and crumbly', texture == 'medium',
                () => setState(() => texture = 'medium')),
            _radio('Loose and gritty', texture == 'light',
                () => setState(() => texture = 'light')),
            _radio('Spongy and very dark', texture == 'organic',
                () => setState(() => texture = 'organic')),

            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: loading ? null : fetchCrops,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade700,
                minimumSize: const Size.fromHeight(48),
              ),
              child: loading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                      'Find Suitable Crops',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= HELPERS =================
  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _radio(String label, bool selected, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Radio<bool>(
            value: true,
            groupValue: selected,
            onChanged: (_) => onTap(),
            activeColor: Colors.green.shade700,
          ),
          Expanded(child: Text(label)),
        ],
      ),
    );
  }
}
