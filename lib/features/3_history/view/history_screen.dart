import 'package:flutter/material.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi historial'),
      ),
      body: const Center(
        child: Text(
          'Aquí irá la lista del historial.\n(Mockup 3)',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}