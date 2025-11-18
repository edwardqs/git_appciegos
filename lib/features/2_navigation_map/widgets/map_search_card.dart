import 'package:flutter/material.dart';

class MapSearchCard extends StatelessWidget {
  final TextEditingController startController;
  final TextEditingController destinationController;
  final List<dynamic> suggestions;
  final Function(dynamic) onTapSuggestion;
  final bool showSuggestions;

  const MapSearchCard({
    super.key,
    required this.startController,
    required this.destinationController,
    required this.suggestions,
    required this.onTapSuggestion,
    this.showSuggestions = false,
  });

  @override
  Widget build(BuildContext context) {
    const Color primaryBlue = Color(0xFF0A4F9C);

    return Positioned(
      top: 40,
      left: 16,
      right: 16,
      child: Column(
        children: [
          // ---- TARJETA DE BÚSQUEDA ----
          Card(
            elevation: 8,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Iconos de ubicación
                      Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          Icon(Icons.circle_outlined, color: primaryBlue),
                          Icon(Icons.more_vert, color: Colors.grey),
                          Icon(Icons.location_on_outlined, color: Colors.grey),
                        ],
                      ),
                      const SizedBox(width: 12),

                      // Campos de texto
                      Expanded(
                        child: Column(
                          children: [
                            _buildTextField(
                              controller: startController,
                              hint: "Mi ubicación",
                              color: primaryBlue,
                            ),
                            const SizedBox(height: 12),
                            _buildTextField(
                              controller: destinationController,
                              hint: "Ubicación destino",
                              color: primaryBlue,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // ---- SUGERENCIAS ----
          if (showSuggestions && suggestions.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(top: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [
                  BoxShadow(color: Colors.black26, blurRadius: 6),
                ],
              ),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: suggestions.length,
                itemBuilder: (context, index) {
                  final feature = suggestions[index];
                  final label = feature['properties']?['label'] ?? 'Sin nombre';
                  return ListTile(
                    leading: const Icon(Icons.location_on, color: primaryBlue),
                    title: Text(
                      label,
                      style: const TextStyle(color: primaryBlue, fontWeight: FontWeight.w600),
                    ),
                    onTap: () => onTapSuggestion(feature),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  /// Campo de texto reutilizable
  static Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required Color color,
  }) {
    return TextField(
      controller: controller,
      cursorColor: color,
      style: TextStyle(color: color, fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.grey[200],
        hintText: hint,
        hintStyle: TextStyle(color: color.withValues(alpha: 0.7)),
        border: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.circular(12),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      ),
    );
  }
}
