import 'package:latlong2/latlong.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
class MapConstants {
  static const String userAgent = 'com.proyectomovilciegos.proyecto_movil_ciegos';
  static const LatLng defaultLocation = LatLng(-12.046374, -77.042793);

  // 2. Leer desde dotenv
  static final String maptilerKey = dotenv.env['MAPTILER_API_KEY'] ?? 'NO_HAY_CLAVE_MAPTILER';
  static final String orsKey = dotenv.env['ORS_API_KEY'] ?? 'NO_HAY_CLAVE_ORS';
}
