import 'package:flutter/material.dart';

class RouteSearchPanel extends StatelessWidget {
  final TextEditingController startController;
  final TextEditingController destinationController;
  final List<dynamic> suggestions;
  final Function(dynamic) onTapSuggestion;
  final bool showSuggestions;

  const RouteSearchPanel({
    super.key,
    required this.startController,
    required this.destinationController,
    required this.suggestions,
    required this.onTapSuggestion,
    required this.showSuggestions,
  });

  @override
  Widget build(BuildContext context) {
    const Color primaryBlue = Color(0xFF0A4F9C);

    return Positioned(
      top: 50,
      left: 16,
      right: 16,
      child: Card(
        color: Colors.white,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 🧭 Título
              Text(
                "¿A dónde quieres ir?",
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "También puedes decir: 'Oye cámara, quiero ir a [destino]'",
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 16),

              // --- 🚗 CAMPOS (Reestructurados) ---
              Column( // <-- CAMBIO: Era un Row
                children: [
                  // --- FILA 1: Mi Ubicación ---
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center, // <-- Alinear verticalmente
                    children: [
                      const Icon(Icons.circle_outlined, color: primaryBlue, size: 28), // <-- Icono 1
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField( // <-- Campo 1
                          controller: TextEditingController(text: "Mi ubicación"),
                          readOnly: true,
                          style: const TextStyle(
                            color: primaryBlue,
                            fontWeight: FontWeight.w600,
                          ),
                          decoration: InputDecoration(
                            border: OutlineInputBorder(
                              borderSide: BorderSide.none,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 12,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  // --- Separador de puntos (alineado) ---
                  Row(
                    children: const [
                      SizedBox(width: 4), // Pequeño ajuste visual
                      Icon(Icons.more_vert, color: Colors.grey, size: 20),
                    ],
                  ),

                  // --- FILA 2: Destino ---
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center, // <-- Alinear verticalmente
                    children: [
                      const Icon(Icons.location_on_outlined, color: primaryBlue, size: 28), // <-- Icono 2
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField( // <-- Campo 2
                          controller: destinationController,
                          style: const TextStyle(
                            color: primaryBlue,
                            fontWeight: FontWeight.w600,
                          ),
                          decoration: InputDecoration(
                            hintText: "Ubicación destino",
                            hintStyle: TextStyle(color: primaryBlue.withValues(alpha: 0.7)),
                            border: OutlineInputBorder(
                              borderSide: BorderSide.none,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 12,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              // --- FIN DE CAMPOS Reestructurados ---

              // 📍 Lista de sugerencias
              if (showSuggestions && suggestions.isNotEmpty) ...[
                const SizedBox(height: 8),
                ListView.builder(
                  itemCount: suggestions.length,
                  shrinkWrap: true,
                  itemBuilder: (context, index) {
                    final s = suggestions[index];
                    return ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.location_on_outlined, color: Colors.grey),
                      title: Text(
                        s['properties']['label'],
                        style: const TextStyle(color: Colors.black87),
                      ),
                      onTap: () => onTapSuggestion(s),
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}