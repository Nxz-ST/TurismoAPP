import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/services/location_service.dart';
import '../../../core/services/supabase_place_service.dart';
import '../../../core/services/google_places_service.dart';
import '../../../core/services/google_routes_service.dart';

import '../models/tourist_place_model.dart';
import 'tourist_place_detail_screen.dart';

import '../../../core/services/report_place_service.dart';

class MapScreen extends StatefulWidget {
  final String initialLayer;
  final List<TouristPlaceModel>? routePlaces;

  const MapScreen({
    super.key,
    this.initialLayer = 'turisticos',
    this.routePlaces,
  });

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  GoogleMapController? mapController;

  LatLng currentPosition = const LatLng(-12.0464, -77.0428);

  bool isLoading = true;
  bool isLoadingServices = false;
  bool isLoadingRoute = false;

  String selectedLayer = 'turisticos';
  String? routeInfo;

  List<TouristPlaceModel> nearbyPlaces = [];
  List<Map<String, dynamic>> servicePlaces = [];

  List<Map<String, dynamic>> reportedPlaces = [];
  Map<String, dynamic>? selectedReport;

  Set<Marker> markers = {};
  Set<Marker> touristMarkers = {};
  Set<Marker> serviceMarkers = {};
  Set<Marker> reportedMarkers = {};
  Set<Polyline> routePolylines = {};

  final SupabasePlaceService _placeService = SupabasePlaceService();
  final GooglePlacesService _googlePlacesService = GooglePlacesService();
  final GoogleRoutesService _routesService = GoogleRoutesService();
  final ReportPlaceService _reportPlaceService = ReportPlaceService();

  @override
  void initState() {
    super.initState();
    _loadMapData();
  }

  Future<void> _loadMapData() async {
    try {
      final Position position = await LocationService.getCurrentLocation();

      currentPosition = LatLng(
        position.latitude,
        position.longitude,
      );

      final data = await _placeService.obtenerLugaresCercanos(
        latitud: currentPosition.latitude,
        longitud: currentPosition.longitude,
        radio: 10000,
      );

      nearbyPlaces = data
          .map((json) => TouristPlaceModel.fromSupabase(json))
          .toList();

      reportedPlaces = await _reportPlaceService.obtenerReportesCercanos(
  latitud: currentPosition.latitude,
  longitud: currentPosition.longitude,
  radio: 10000,
);

touristMarkers = {
  Marker(
    markerId: const MarkerId('current_location'),
    position: currentPosition,
    infoWindow: const InfoWindow(
      title: 'Tu ubicación',
    ),
  ),

  ...nearbyPlaces.map(
    (place) => Marker(
      markerId: MarkerId('tourist_${place.id}'),
      position: LatLng(place.latitud, place.longitud),
      infoWindow: InfoWindow(
        title: place.nombre,
        snippet: place.distrito,
      ),
      onTap: () {
        setState(() {
          selectedReport = null;
        });
      },
    ),
  ),
};

reportedMarkers = reportedPlaces.map((report) {
  return Marker(
    markerId: MarkerId('reported_${report['id']}'),
    position: LatLng(
      double.parse(report['latitud'].toString()),
      double.parse(report['longitud'].toString()),
    ),
    icon: BitmapDescriptor.defaultMarkerWithHue(
      BitmapDescriptor.hueViolet,
    ),
    infoWindow: InfoWindow(
      title: report['nombre'] ?? 'Lugar reportado',
      snippet: 'Pendiente de revisión',
    ),
    onTap: () {
      setState(() {
        selectedLayer = 'turisticos';
        selectedReport = report;
      });
    },
  );
}).toSet();

markers = {
  ...touristMarkers,
  ...reportedMarkers,
};

if (widget.routePlaces != null &&
    widget.routePlaces!.isNotEmpty) {
  nearbyPlaces = widget.routePlaces!;

  touristMarkers = {
    Marker(
      markerId: const MarkerId('current_location'),
      position: currentPosition,
      infoWindow: const InfoWindow(
        title: 'Tu ubicación',
      ),
    ),

    ...nearbyPlaces.map(
      (place) => Marker(
        markerId: MarkerId('route_${place.id}'),
        position: LatLng(
          place.latitud,
          place.longitud,
        ),
        infoWindow: InfoWindow(
          title: place.nombre,
          snippet: 'Parada del recorrido',
        ),
      ),
    ),
  };

  markers = {
    ...touristMarkers,
    ...reportedMarkers,
  };
}

      setState(() {
        isLoading = false;
      });
      if (widget.initialLayer == 'restaurant') {
  _loadNearbyServices('restaurant', 'restaurant');
}

if (widget.initialLayer == 'lodging') {
  _loadNearbyServices('lodging', 'lodging');
}

if (widget.initialLayer == 'pharmacy') {
  _loadNearbyServices('pharmacy', 'pharmacy');
}

if (widget.initialLayer == 'gas_station') {
  _loadNearbyServices('gas_station', 'gas_station');
}
    } catch (e) {
      debugPrint('Error cargando lugares desde Supabase: $e');

      setState(() {
        isLoading = false;
      });
      
    }
  }

  Future<void> _loadNearbyServices(
    String layer,
    String type,
  ) async {
    try {
      setState(() {
        selectedLayer = layer;
        isLoadingServices = true;
        servicePlaces = [];
        serviceMarkers = {};
        routePolylines = {};
        routeInfo = null;
        markers = {...touristMarkers};
      });

      final places = await _googlePlacesService.getNearbyPlaces(
        lat: currentPosition.latitude,
        lng: currentPosition.longitude,
        type: type,
        radius: 3000,
      );

      servicePlaces = places;

      serviceMarkers = places.map((place) {
        final location = place['location'];

        return Marker(
          markerId: MarkerId('service_${place['id']}'),
          position: LatLng(
            location['latitude'],
            location['longitude'],
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueAzure,
          ),
          infoWindow: InfoWindow(
            title: place['displayName']?['text'] ?? 'Servicio cercano',
            snippet: place['formattedAddress'] ?? '',
          ),
        );
      }).toSet();

      setState(() {
        markers = {
          ...touristMarkers,
          ...serviceMarkers,
        };
        isLoadingServices = false;
      });
    } catch (e) {
      debugPrint('Error cargando servicios Google Places: $e');

      setState(() {
        isLoadingServices = false;
      });
    }
  }

  void _showOnlyTouristPlaces() {
    setState(() {
      selectedLayer = 'turisticos';
      servicePlaces = [];
      serviceMarkers = {};
      routePolylines = {};
      routeInfo = null;
      markers = {...touristMarkers};
    });
  }

  Future<void> _drawRouteTo({
    required double destinationLat,
    required double destinationLng,
  }) async {
    try {
      setState(() {
        isLoadingRoute = true;
        routeInfo = null;
      });

      final route = await _routesService.getRoute(
        originLat: currentPosition.latitude,
        originLng: currentPosition.longitude,
        destinationLat: destinationLat,
        destinationLng: destinationLng,
      );

      final encodedPolyline = route['polyline']['encodedPolyline'];
      final points = _decodePolyline(encodedPolyline);

      final distanceMeters = route['distanceMeters'] ?? 0;
      final durationText = route['duration'] ?? '0s';

      setState(() {
        routePolylines = {
          Polyline(
            polylineId: const PolylineId('route'),
            points: points,
            width: 6,
            color: AppColors.primary,
          ),
        };

        routeInfo =
            '${(distanceMeters / 1000).toStringAsFixed(1)} km • ${_formatDuration(durationText)}';

        isLoadingRoute = false;
      });
    } catch (e) {
      debugPrint('Error dibujando ruta: $e');

      setState(() {
        isLoadingRoute = false;
      });
    }
  }

  List<LatLng> _decodePolyline(String encoded) {
    final List<LatLng> points = [];

    int index = 0;
    int lat = 0;
    int lng = 0;

    while (index < encoded.length) {
      int b;
      int shift = 0;
      int result = 0;

      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);

      final int dlat =
          ((result & 1) != 0) ? ~(result >> 1) : (result >> 1);
      lat += dlat;

      shift = 0;
      result = 0;

      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);

      final int dlng =
          ((result & 1) != 0) ? ~(result >> 1) : (result >> 1);
      lng += dlng;

      points.add(
        LatLng(lat / 1E5, lng / 1E5),
      );
    }

    return points;
  }

  String _formatDuration(String duration) {
    final seconds = int.tryParse(duration.replaceAll('s', '')) ?? 0;
    final minutes = (seconds / 60).round();

    if (minutes < 60) {
      return '$minutes min';
    }

    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;

    return '${hours}h ${remainingMinutes}min';
  }

  double _distanceToTouristPlace(TouristPlaceModel place) {
    return Geolocator.distanceBetween(
          currentPosition.latitude,
          currentPosition.longitude,
          place.latitud,
          place.longitud,
        ) /
        1000;
  }

  double _distanceToService(Map<String, dynamic> place) {
    final location = place['location'];

    if (location == null) return 0;

    return Geolocator.distanceBetween(
          currentPosition.latitude,
          currentPosition.longitude,
          location['latitude'],
          location['longitude'],
        ) /
        1000;
  }

  LatLng? _serviceLatLng(Map<String, dynamic> place) {
    final location = place['location'];

    if (location == null) return null;

    return LatLng(
      location['latitude'],
      location['longitude'],
    );
  }

  String _layerTitle() {
    switch (selectedLayer) {
      case 'restaurant':
        return 'Restaurantes cercanos';
      case 'lodging':
        return 'Hoteles cercanos';
      case 'pharmacy':
        return 'Farmacias cercanas';
      case 'gas_station':
        return 'Grifos cercanos';
      case 'atm':
        return 'Cajeros cercanos';
      default:
        return 'Lugares turísticos cerca de ti';
    }
  }

  IconData _serviceIcon() {
    switch (selectedLayer) {
      case 'restaurant':
        return Icons.restaurant;
      case 'lodging':
        return Icons.hotel;
      case 'pharmacy':
        return Icons.local_pharmacy;
      case 'gas_station':
        return Icons.local_gas_station;
      case 'atm':
        return Icons.atm;
      default:
        return Icons.place;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : Stack(
              children: [
                GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: currentPosition,
                    zoom: 13,
                  ),
                  myLocationEnabled: true,
                  myLocationButtonEnabled: true,
                  markers: markers,
                  polylines: routePolylines,
                  onMapCreated: (controller) {
                    mapController = controller;
                  },
                ),

                Positioned(
                  top: 55,
                  left: 20,
                  right: 20,
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.search,
                              color: AppColors.textLight,
                            ),

                            const SizedBox(width: 10),

                            Expanded(
                              child: Text(
                                widget.routePlaces != null
                                  ? '${nearbyPlaces.length} paradas del recorrido'
                                  : selectedLayer == 'turisticos'
                                    ? nearbyPlaces.isEmpty
                                      ? 'No hay lugares turísticos cerca'
                                      : '${nearbyPlaces.length} lugares turísticos cerca de ti'
                                    : servicePlaces.isEmpty
                                        ? _layerTitle()
                                        : '${servicePlaces.length} ${_layerTitle().toLowerCase()}',
                                style: const TextStyle(
                                  color: AppColors.textDark,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),

                            if (isLoadingServices || isLoadingRoute)
                              const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      SizedBox(
                        height: 42,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            _layerChip(
                              'Turísticos',
                              'turisticos',
                              Icons.place,
                              onTap: _showOnlyTouristPlaces,
                            ),
                            _layerChip(
                              'Restaurantes',
                              'restaurant',
                              Icons.restaurant,
                              onTap: () {
                                _loadNearbyServices(
                                  'restaurant',
                                  'restaurant',
                                );
                              },
                            ),
                            _layerChip(
                              'Hoteles',
                              'lodging',
                              Icons.hotel,
                              onTap: () {
                                _loadNearbyServices(
                                  'lodging',
                                  'lodging',
                                );
                              },
                            ),
                            _layerChip(
                              'Farmacias',
                              'pharmacy',
                              Icons.local_pharmacy,
                              onTap: () {
                                _loadNearbyServices(
                                  'pharmacy',
                                  'pharmacy',
                                );
                              },
                            ),
                            _layerChip(
                              'Grifos',
                              'gas_station',
                              Icons.local_gas_station,
                              onTap: () {
                                _loadNearbyServices(
                                  'gas_station',
                                  'gas_station',
                                );
                              },
                            ),
                            _layerChip(
                              'Cajeros',
                              'atm',
                              Icons.atm,
                              onTap: () {
                                _loadNearbyServices(
                                  'atm',
                                  'atm',
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                if (routeInfo != null)
                  Positioned(
                    top: 155,
                    left: 20,
                    right: 20,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.12),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.route,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              routeInfo!,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                routeInfo = null;
                                routePolylines = {};
                              });
                            },
                            child: const Icon(
                              Icons.close,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                Positioned(
                  bottom: 25,
                  left: 0,
                  right: 0,
                  child: SizedBox(
                    height: 165,
                    child: selectedReport != null
    ? _buildReportedPlaceCard(selectedReport!)
    : selectedLayer == 'turisticos'
        ? _buildTouristCards()
        : _buildServiceCards(),
                  ),
                ),
              ],
            ),
    );
  }

Widget _buildTouristCards() {
  if (nearbyPlaces.isEmpty) {
    return _emptyCard(
      'No se encontraron atractivos turísticos registrados cerca de tu ubicación actual.',
    );
  }

  return ListView.separated(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    scrollDirection: Axis.horizontal,
    itemCount: nearbyPlaces.length,
    separatorBuilder: (_, __) => const SizedBox(width: 14),
    itemBuilder: (context, index) {
      final place = nearbyPlaces[index];

      final photoFuture = _googlePlacesService.getTouristPhotoUrl(
        name: place.nombre,
        lat: place.latitud,
        lng: place.longitud,
      );

      return _touristPlaceCard(
        place,
        photoFuture,
      );
    },
  );
}

Widget _buildReportedPlaceCard(Map<String, dynamic> report) {
  final fotoUrl = report['foto_url']?.toString();
  final nombre = report['nombre']?.toString() ?? 'Lugar reportado';
  final descripcion =
      report['descripcion']?.toString() ?? 'Sin descripción registrada.';
  final categoria =
      report['categoria_ia']?.toString() ?? 'Sin categoría';
  final confianza = double.tryParse(
        report['confianza_ia']?.toString() ?? '0',
      ) ??
      0;

  final lat = double.tryParse(report['latitud'].toString()) ?? 0;
  final lng = double.tryParse(report['longitud'].toString()) ?? 0;

  final distance = Geolocator.distanceBetween(
        currentPosition.latitude,
        currentPosition.longitude,
        lat,
        lng,
      ) /
      1000;

  return ListView(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    scrollDirection: Axis.horizontal,
    children: [
      Container(
        width: 340,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: [
            Container(
              width: 92,
              height: 110,
              decoration: BoxDecoration(
                color: Colors.purple.withOpacity(0.1),
                borderRadius: BorderRadius.circular(18),
              ),
              clipBehavior: Clip.antiAlias,
              child: fotoUrl == null || fotoUrl.isEmpty
                  ? const Icon(
                      Icons.image_outlined,
                      color: Colors.purple,
                      size: 38,
                    )
                  : Image.network(
                      fotoUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) {
                        return const Icon(
                          Icons.image_outlined,
                          color: Colors.purple,
                          size: 38,
                        );
                      },
                    ),
            ),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: const [
                      Icon(
                        Icons.pending_actions,
                        color: Colors.purple,
                        size: 16,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Pendiente',
                        style: TextStyle(
                          color: Colors.purple,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 4),

                  Text(
                    nombre,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    descripcion,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textLight,
                      fontSize: 12,
                    ),
                  ),

                  const Spacer(),

                  Text(
                    'Prediccion: $categoria • ${(confianza * 100).toStringAsFixed(0)}%',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Row(
                    children: [
                      const Icon(
                        Icons.near_me,
                        size: 15,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${distance.toStringAsFixed(1)} km',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedReport = null;
                          });
                        },
                        child: const Icon(
                          Icons.close,
                          size: 18,
                          color: AppColors.textLight,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

  Widget _buildServiceCards() {
    if (isLoadingServices) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (servicePlaces.isEmpty) {
      return _emptyCard(
        'No se encontraron servicios cercanos para esta categoría.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      scrollDirection: Axis.horizontal,
      itemCount: servicePlaces.length,
      separatorBuilder: (_, __) => const SizedBox(width: 14),
      itemBuilder: (context, index) {
        final place = servicePlaces[index];
        return _servicePlaceCard(place);
      },
    );
  }

  Widget _layerChip(
    String label,
    String layer,
    IconData icon, {
    required VoidCallback onTap,
  }) {
    final bool isSelected = selectedLayer == layer;

    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 9,
          ),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : AppColors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 17,
                color: isSelected ? Colors.white : AppColors.primary,
              ),

              const SizedBox(width: 6),

              Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textDark,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _emptyCard(String message) {
    return Center(
      child: Container(
        width: 310,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.textLight,
            height: 1.4,
          ),
        ),
      ),
    );
  }

Widget _touristPlaceCard(
  TouristPlaceModel place,
  Future<String?> photoFuture,
) {
  final distance = _distanceToTouristPlace(place);

  return GestureDetector(
    onTap: () {
      _drawRouteTo(
        destinationLat: place.latitud,
        destinationLng: place.longitud,
      );

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => TouristPlaceDetailScreen(
            place: place,
            distance: distance,
          ),
        ),
      );
    },
    child: Container(
      width: 310,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          FutureBuilder<String?>(
            future: photoFuture,
            builder: (context, snapshot) {
              final photoUrl = snapshot.data;

              return Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(18),
                ),
                clipBehavior: Clip.antiAlias,
                child: photoUrl == null
                    ? const Icon(
                        Icons.place,
                        color: AppColors.primary,
                        size: 36,
                      )
                    : Image.network(
                        photoUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) {
                          return const Icon(
                            Icons.place,
                            color: AppColors.primary,
                            size: 36,
                          );
                        },
                      ),
              );
            },
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  place.nombre,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  place.categoria,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textLight,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  '${place.distrito}, ${place.provincia}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textLight,
                    fontSize: 13,
                  ),
                ),

                const Spacer(),

                Row(
                  children: [
                    const Icon(
                      Icons.near_me,
                      size: 16,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${distance.toStringAsFixed(1)} km',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

  Widget _servicePlaceCard(Map<String, dynamic> place) {
    final name = place['displayName']?['text'] ?? 'Servicio cercano';
    final address = place['formattedAddress'] ?? 'Dirección no disponible';
    final rating = place['rating'];
    final distance = _distanceToService(place);
    final photoUrl = _googlePlacesService.getPhotoUrl(place);

    return GestureDetector(
      onTap: () {
        final latLng = _serviceLatLng(place);

        if (latLng != null) {
          mapController?.animateCamera(
            CameraUpdate.newLatLngZoom(
              latLng,
              16,
            ),
          );

          _drawRouteTo(
            destinationLat: latLng.latitude,
            destinationLng: latLng.longitude,
          );
        }
      },
      child: Container(
        width: 320,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: [
Container(
  width: 72,
  height: 72,
  decoration: BoxDecoration(
    color: AppColors.primary.withOpacity(0.1),
    borderRadius: BorderRadius.circular(18),
  ),
  clipBehavior: Clip.antiAlias,
  child: photoUrl == null
      ? Icon(
          _serviceIcon(),
          color: AppColors.primary,
          size: 34,
        )
      : Image.network(
          photoUrl,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) {
            return Icon(
              _serviceIcon(),
              color: AppColors.primary,
              size: 34,
            );
          },
        ),
),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    address,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textLight,
                      fontSize: 13,
                    ),
                  ),

                  const Spacer(),

                  Row(
                    children: [
                      if (rating != null) ...[
                        const Icon(
                          Icons.star,
                          size: 16,
                          color: Colors.amber,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          rating.toString(),
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 14),
                      ],

                      const Icon(
                        Icons.near_me,
                        size: 16,
                        color: AppColors.primary,
                      ),

                      const SizedBox(width: 4),

                      Text(
                        '${distance.toStringAsFixed(1)} km',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}