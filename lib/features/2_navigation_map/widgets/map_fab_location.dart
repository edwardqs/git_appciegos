import 'package:flutter/material.dart';

class MapFabLocation extends StatelessWidget {
  final VoidCallback onPressed;

  const MapFabLocation({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 100,
      right: 16,
      child: FloatingActionButton(
        onPressed: onPressed,
        backgroundColor: Colors.white,
        child: const Icon(Icons.my_location, color: Colors.blue),
      ),
    );
  }
}
