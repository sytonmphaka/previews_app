import 'package:flutter/material.dart';
import 'malangizo_tab.dart';
import 'ulos_wamatsiku_7_tab.dart';
import 'ulosi_wamiyezi_tab.dart';
import 'chenjezo_tab.dart';


class ZanyengoPage extends StatefulWidget {
  const ZanyengoPage({super.key});

  @override
  State<ZanyengoPage> createState() => _ZanyengoPageState();
}

class _ZanyengoPageState extends State<ZanyengoPage> {
  final List<String> tabs = [
    "Malangizo",
    "Ulosi wamatsiku 7",
    "Ulosi wamiyezi ingapo",
    "Chenjezo"
  ];

  int selectedTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Zanyengo",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: Colors.green.shade800,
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
                color: selected ? Colors.green.shade800 : Colors.green.shade600,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                tabs[index],
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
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
        return const MalangizoTab(); // self-contained, can be offline
      case 1:
        return const UlosWamatsiku7Tab(); // already offline-capable
case 2:
      return const UlosiWamiyeziTab(); // NEW TAB
case 3:
  return const ChenjezoTab();

      default:
        return Center(
          child: Text(
            "Hi, I’m ${tabs[selectedTabIndex]}",
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        );
    }
  }
}
                                                                                    