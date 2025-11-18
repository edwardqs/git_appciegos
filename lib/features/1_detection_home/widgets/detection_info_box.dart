import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

/// Widget reutilizable para mostrar la información de detección.
class DetectionInfoBox extends StatelessWidget {
  final String title;
  final String distance;
  final String direction;

  const DetectionInfoBox({
    super.key,
    required this.title,
    required this.distance,
    required this.direction,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Semantics(
        label: "$title. Distancia: $distance. Dirección: $direction.",
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Distancia: $distance - Dirección: $direction',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
