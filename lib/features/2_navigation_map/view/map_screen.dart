import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'; // <-- 1. IMPORTAR
import 'package:go_router/go_router.dart'; // <-- 2. IMPORTAR
import '../../../core/theme/app_colors.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;

// Widgets
import '../widgets/route_search_panel.dart';
// import '../widgets/map_share_button.dart'; // <-- Ya no lo usamos
import '../widgets/map_fab_location.dart';

// Utils
import '../utils/map_constants.dart';
import '../utils/map_colors.dart';
import '../controller/route_provider.dart'; // <-- 3. IMPORTAR EL NUEVO PROVIDER

// <-- 4. CAMBIAR A ConsumerStatefulWidget
class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState(); // <-- 5. CAMBIAR
}

// <-- 6. CAMBIAR A ConsumerState
class _MapScreenState extends ConsumerState<MapScreen> {
  final MapController _mapController = MapController();
  final TextEditingController _destinationController = TextEditingController();

  // final String _maptilerApiKey = MapConstants.maptilerKey; // Eliminado por no usarse
  final String _orsApiKey = MapConstants.orsKey;

  LatLng? _currentLocation;
  LatLng? _destinationLocation;
  List<LatLng> _routePoints = [];
  List<dynamic> _suggestions = [];
  bool _isLoading = true;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _initializePosition();
    _destinationController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _destinationController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _initializePosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return _stopLoading();

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return _stopLoading();
    }

    if (permission == LocationPermission.deniedForever) return _stopLoading();

    try {
      const LocationSettings locationSettings = LocationSettings(
        accuracy: LocationAccuracy.high,
      );

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: locationSettings,
      ).timeout(const Duration(seconds: 10));

      setState(() {
        _currentLocation = LatLng(pos.latitude, pos.longitude);
        _isLoading = false;
      });

      _mapController.move(_currentLocation!, 16);
    } catch (e) {
      debugPrint('Error ubicación: $e');
      _stopLoading();
    }
  }

  void _stopLoading() => setState(() => _isLoading = false);

  void _onSearchChanged() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (_destinationController.text.length > 2) {
        _fetchAutocomplete(_destinationController.text);
      } else {
        setState(() => _suggestions = []);
      }
    });
  }

  Future<void> _fetchAutocomplete(String query) async {
    final lat = _currentLocation?.latitude ?? MapConstants.defaultLocation.latitude;
    final lon = _currentLocation?.longitude ?? MapConstants.defaultLocation.longitude;

    final url =
        'https://api.openrouteservice.org/geocode/autocomplete?api_key=$_orsApiKey&text=$query&focus.point.lon=$lon&focus.point.lat=$lat';

    try {
      final res = await http.get(Uri.parse(url));
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        setState(() => _suggestions = data['features']);
      }
    } catch (e) {
      debugPrint('Error ORS: $e');
    }
  }

  Future<void> _onSuggestionTapped(dynamic feature) async {
    final coords = feature['geometry']['coordinates'];
    final LatLng destination = LatLng(coords[1], coords[0]);

    _destinationController.removeListener(_onSearchChanged);
    _destinationController.text = feature['properties']['label'];

    setState(() {
      _destinationLocation = destination;
      _suggestions = [];
    });

    Future.delayed(const Duration(milliseconds: 300), () {
      _destinationController.addListener(_onSearchChanged);
    });

    await _drawRoute();
  }

  Future<void> _drawRoute() async {
    if (_currentLocation == null || _destinationLocation == null) return;

    final url =
        'https://api.openrouteservice.org/v2/directions/driving-car?api_key=$_orsApiKey&start=${_currentLocation!.longitude},${_currentLocation!.latitude}&end=${_destinationLocation!.longitude},${_destinationLocation!.latitude}';

    try {
      final res = await http.get(Uri.parse(url));
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        final coords = data['features'][0]['geometry']['coordinates'] as List;
        final route = coords.map((c) => LatLng(c[1], c[0])).toList();
        setState(() => _routePoints = route);
        _mapController.move(_destinationLocation!, 15);
      }
    } catch (e) {
      debugPrint('Error trazar ruta: $e');
    }
  }

  List<Marker> _buildMarkers() {
    return [
      if (_currentLocation != null)
        Marker(
          point: _currentLocation!,
          width: 50,
          height: 50,
          child: const Icon(Icons.my_location, color: Colors.blue, size: 40),
        ),
      if (_destinationLocation != null)
        Marker(
          point: _destinationLocation!,
          width: 50,
          height: 50,
          child: const Icon(Icons.location_pin, color: Colors.red, size: 45),
        ),
    ];
  }

  // --- 7. NUEVA FUNCIÓN PARA EL BOTÓN ---
  void _startNavigation() {
    // 1. Guardamos la ruta en el provider
    ref.read(navigationRouteProvider.notifier).setRoute(_routePoints);

    // 2. Navegamos a la pantalla de la cámara (Home)
    GoRouter.of(context).go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final String mapUrl =
        'https://api.maptiler.com/maps/streets-v4/{z}/{x}/{y}@2x.png?key=Iehyq7K7AM2kXGe17x0i';

    return Scaffold(
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: MapConstants.defaultLocation,
              initialZoom: 13,
            ),
            children: [
              TileLayer(
                urlTemplate: mapUrl,
                userAgentPackageName: MapConstants.userAgent,
              ),
              if (_routePoints.isNotEmpty)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: _routePoints,
                      strokeWidth: 5,
                      color: MapColors.routeColor,
                    ),
                  ],
                ),
              MarkerLayer(markers: _buildMarkers()),
            ],
          ),
          if (_isLoading)
            const Center(child: CircularProgressIndicator(color: Colors.orange)),

          RouteSearchPanel(
            startController: TextEditingController(text: "Mi ubicación"),
            destinationController: _destinationController,
            suggestions: _suggestions,
            onTapSuggestion: _onSuggestionTapped,
            showSuggestions: _suggestions.isNotEmpty,
          ),

          // --- 8. BOTÓN DE NAVEGACIÓN (REEMPLAZA A MapShareButton) ---
          if (_routePoints.isNotEmpty) // Solo se muestra si hay una ruta
            Positioned(
              bottom: 24,
              left: 16,
              right: 16,
              child: ElevatedButton.icon(
                onPressed: _startNavigation,
                icon: const Icon(Icons.navigation_outlined),
                label: const Text('Iniciar Navegación'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary, // Color naranja (Corregido)
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

          MapFabLocation(
            onPressed: () {
              if (_currentLocation != null) {
                _mapController.move(_currentLocation!, 16);
              }
            },
          ),
        ],
      ),
    );
  }
}