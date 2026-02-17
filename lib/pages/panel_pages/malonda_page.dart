import 'package:flutter/material.dart';

class MalondaPage extends StatelessWidget {
  const MalondaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Malonda')),
      body: const Center(child: Text('Hello Malonda Page')),
    );
  }
}
