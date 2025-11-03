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

              // 🚗 Campos
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    children: const [
                      Icon(Icons.circle_outlined, color: Color(0xFF0A4F9C)),
                      SizedBox(height: 8),
                      Icon(Icons.more_vert, color: Colors.grey),
                      SizedBox(height: 8),
                      Icon(Icons.location_on_outlined, color: Color(0xFF0A4F9C)),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      children: [
                        TextField(
                          controller: TextEditingController(text: "Mi ubicación"),
                          readOnly: true,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.grey[200],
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
                        const SizedBox(height: 12),
                        TextField(
                          controller: destinationController,
                          decoration: InputDecoration(
                            hintText: "Ubicación destino",
                            filled: true,
                            fillColor: Colors.grey[200],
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
                      ],
                    ),
                  ),
                ],
              ),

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
