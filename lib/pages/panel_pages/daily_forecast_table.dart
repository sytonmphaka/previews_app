import 'package:flutter/material.dart';

class DailyForecastTable extends StatelessWidget {
  final String date;
  final Map<String, dynamic> hours;

  const DailyForecastTable({super.key, required this.date, required this.hours});

  @override
  Widget build(BuildContext context) {
    final List<String> sortedHours = hours.keys.toList()
      ..sort((a, b) => int.parse(a).compareTo(int.parse(b)));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Date header
        Text(date, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 6),

        // Vertical scroll
        LayoutBuilder(
          builder: (context, constraints) {
            double columnWidth = constraints.maxWidth / 6; // 6 columns
            return SingleChildScrollView(
              scrollDirection: Axis.vertical,
              child: Column(
                children: [
                  // Header row
                  Row(
                    children: const [
                      _TableCell(text: 'Time'),
                      _TableCell(text: 'Max Temp'),
                      _TableCell(text: 'Min Temp'),
                      _TableCell(text: 'Rainfall'),
                      _TableCell(text: 'Wind Speed'),
                      _TableCell(text: 'Wind Dir'),
                    ],
                  ),
                  const Divider(height: 1, color: Colors.black54),

                  // Data rows
                  ...sortedHours.map((h) {
                    final row = hours[h];
                    return Row(
                      children: [
                        _TableCell(text: h),
                        _TableCell(text: row['Max Temp'] ?? '--'),
                        _TableCell(text: row['Min Temp'] ?? '--'),
                        _TableCell(text: row['Rainfall'] ?? '--'),
                        _TableCell(text: row['Wind Speed'] ?? '--'),
                        _TableCell(text: row['Wind Direction'] ?? '--'),
                      ],
                    );
                  }).toList(),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

// TableCell widget to auto-fit each column
class _TableCell extends StatelessWidget {
  final String text;
  const _TableCell({required this.text});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          border: Border(
            right: BorderSide(color: Colors.black12),
          ),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 14),
        ),
      ),
    );
  }
}
