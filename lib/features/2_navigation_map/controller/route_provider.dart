import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

/// Este Provider almacenará la lista de coordenadas de la ruta
/// que el usuario debe seguir.
///
/// Si la lista está vacía, no hay navegación activa.
/// Si la lista tiene puntos, la navegación está en curso.
class NavigationRoute extends Notifier<List<LatLng>> {
  @override
  List<LatLng> build() => <LatLng>[];

  void setRoute(List<LatLng> route) => state = route;
  void clear() => state = <LatLng>[];
}

final navigationRouteProvider = NotifierProvider<NavigationRoute, List<LatLng>>(NavigationRoute.new);
