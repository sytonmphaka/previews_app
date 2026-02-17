import 'package:flutter/material.dart';

import 'malangizo1.dart';

import 'kalendala_tab.dart';
import 'tizilombo_tab.dart';
import 'matenda_tab.dart';
import 'thilira_tab.dart';

class ZaulimiPage extends StatefulWidget {
  const ZaulimiPage({super.key});

  @override
  State<ZaulimiPage> createState() => _ZaulimiPageState();
}

class _ZaulimiPageState extends State<ZaulimiPage> {
  final List<String> tabs = [
    "Malangizo",
    "Kalendala",
    "Tizilombo",
    "Matenda",
    "Thilira"
  ];

  int selectedTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Zaulimi"),
        backgroundColor: Colors.green.shade800,
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: _buildTabs(),
        ),
      ),
      body: _buildTabContent(),
    );
  }

  Widget _buildTabs() {
    return Container(
      color: Colors.green.shade600,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(tabs.length, (index) {
          final bool selected = index == selectedTabIndex;

          return GestureDetector(
            onTap: () {
              setState(() {
                selectedTabIndex = index;
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
              decoration: BoxDecoration(
                color: selected
                    ? Colors.green.shade800
                    : Colors.green.shade600,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                tabs[index],
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildTabContent() {
    switch (selectedTabIndex) {
      case 0:
        return const Malangizo1();
      case 1:
        return const KalendalaTab();
      case 2:
        return const TizilomboTab();
      case 3:
        return const MatendaTab();
      case 4:
        return const ThiliraTab();
      default:
        return const Center(child: Text("Unknown tab"));
    }
  }
}
