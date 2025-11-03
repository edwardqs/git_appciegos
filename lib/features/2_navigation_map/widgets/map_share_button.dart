import 'package:flutter/material.dart';
import '../utils/map_colors.dart';

class MapShareButton extends StatelessWidget {
  const MapShareButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 24,
      left: 16,
      right: 16,
      child: ElevatedButton.icon(
        onPressed: () {},
        icon: const Icon(Icons.share),
        label: const Text('Compartir ubicación en tiempo real'),
        style: ElevatedButton.styleFrom(
          backgroundColor: MapColors.buttonPrimary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
      ),
    );
  }
}
