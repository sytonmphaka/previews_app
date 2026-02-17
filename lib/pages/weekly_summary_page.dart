import 'package:flutter/material.dart';

class WeeklySummaryPage extends StatelessWidget {
  final String district;
  final List<String> summary;

  const WeeklySummaryPage({super.key, required this.district, required this.summary});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Weekly Summary - $district'),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: ListView.separated(
          itemCount: summary.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            return Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.shade100.withOpacity(0.3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                summary[index],
                style: const TextStyle(fontSize: 14),
              ),
            );
          },
        ),
      ),
    );
  }
}
