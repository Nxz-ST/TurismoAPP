import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/services/location_service.dart';
import '../../../core/services/supabase_place_service.dart';

import '../../places/models/tourist_place_model.dart';
import '../../places/screens/map_screen.dart';
import '../../places/screens/register_place_screen.dart';
import '../../places/screens/tourist_place_detail_screen.dart';
import '../../profile/screens/profile_screen.dart';
import '../../routes/screens/suggested_routes_screen.dart';
import '../../routes/screens/tourism_plan_detail_screen.dart';

import '../../../core/services/google_places_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final SupabasePlaceService _placeService = SupabasePlaceService();
  final GooglePlacesService _googlePlacesService = GooglePlacesService();

  bool isLoading = true;
  Position? currentPosition;
  List<TouristPlaceModel> recommendedPlaces = [];

  @override
  void initState() {
    super.initState();
    _loadRecommendedPlaces();
  }

  Future<void> _loadRecommendedPlaces() async {
    try {
      final position = await LocationService.getCurrentLocation();

      final data = await _placeService.obtenerLugaresCercanos(
        latitud: position.latitude,
        longitud: position.longitude,
        radio: 10000,
      );

      final places = data
          .map((json) => TouristPlaceModel.fromSupabase(json))
          .take(9)
          .toList();

      setState(() {
        currentPosition = position;
        recommendedPlaces = places;
        isLoading = false;
      });
    } catch (e) {
      debugPrint('Error cargando recomendados: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  double _distanceToPlace(TouristPlaceModel place) {
    if (currentPosition == null) return 0;

    return Geolocator.distanceBetween(
          currentPosition!.latitude,
          currentPosition!.longitude,
          place.latitud,
          place.longitud,
        ) /
        1000;
  }

void _openTouristMap() {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => const MapScreen(),
    ),
  );
}

void _openRestaurantMap() {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => const MapScreen(
        initialLayer: 'restaurant',
      ),
    ),
  );
}

void _openHotelMap() {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => const MapScreen(
        initialLayer: 'lodging',
      ),
    ),
  );
}

void _openServicesMap() {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => const MapScreen(
        initialLayer: 'pharmacy',
      ),
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        onTap: (index) {
          if (index == 1) _openTouristMap();

          if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const RegisterPlaceScreen(),
              ),
            );
          }

          if (index == 3) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ProfileScreen(),
              ),
            );
          }
        },
        selectedItemColor: AppColors.primary,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Inicio',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map_outlined),
            label: 'Explorar',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle),
            label: 'Registrar',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Perfil',
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 28),
              _buildSearch(),
              const SizedBox(height: 28),

              const Text(
                'Explora cerca de ti',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 18),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildExploreOption(
                    Icons.place,
                    'Turísticos',
                    _openTouristMap,
                  ),
                  _buildExploreOption(
                    Icons.restaurant,
                    'Restaurantes',
                    _openRestaurantMap,
                  ),
                  _buildExploreOption(
                    Icons.hotel,
                    'Hoteles',
                    _openHotelMap,
                  ),
                  _buildExploreOption(
                    Icons.local_gas_station,
                    'Servicios',
                    _openServicesMap,
                  ),
                ],
              ),

              const SizedBox(height: 32),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Lugares recomendados',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  GestureDetector(
                    onTap: _openTouristMap,
                    child: const Text(
                      'Ver todos',
                      style: TextStyle(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              if (isLoading)
                const Center(child: CircularProgressIndicator())
              else if (recommendedPlaces.isEmpty)
                _emptyRecommendedCard()
              else
                ...recommendedPlaces.take(3).map(
                  (place) => Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: _buildPlaceCard(place),
                  ),
                ),

              const SizedBox(height: 18),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Planes turísticos para hoy',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SuggestedRoutesScreen(),
                        ),
                      );
                    },
                    child: const Text(
                      'Ver todos',
                      style: TextStyle(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              if (recommendedPlaces.isEmpty)
  _emptyRouteCard()
else
  ..._buildTourismPlans(),

const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hola, Mariana 👋',
              style: TextStyle(
                fontSize: 16,
                color: AppColors.textLight,
              ),
            ),
            SizedBox(height: 4),
            Text(
              '¿Qué deseas explorar hoy?',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
          ],
        ),
        CircleAvatar(
          radius: 24,
          backgroundColor: AppColors.primary.withOpacity(0.1),
          child: const Icon(
            Icons.notifications_none,
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildSearch() {
    return TextField(
      decoration: InputDecoration(
        hintText: 'Buscar lugares...',
        prefixIcon: const Icon(Icons.search),
        filled: true,
        fillColor: AppColors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildExploreOption(
    IconData icon,
    String title,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              icon,
              color: AppColors.primary,
              size: 30,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: 75,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyRecommendedCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: const Text(
        'No se encontraron atractivos turísticos cercanos a tu ubicación actual.',
        style: TextStyle(
          color: AppColors.textLight,
          height: 1.4,
        ),
      ),
    );
  }

Widget _buildPlaceCard(TouristPlaceModel place) {
  final distance = _distanceToPlace(place);

  final photoFuture = _googlePlacesService.getTouristPhotoUrl(
    name: place.nombre,
    lat: place.latitud,
    lng: place.longitud,
  );

  return GestureDetector(
    onTap: () {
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
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          FutureBuilder<String?>(
            future: photoFuture,
            builder: (context, snapshot) {
              final photoUrl = snapshot.data;

              return Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(18),
                ),
                clipBehavior: Clip.antiAlias,
                child: photoUrl == null
                    ? const Icon(
                        Icons.place,
                        size: 42,
                        color: AppColors.primary,
                      )
                    : Image.network(
                        photoUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) {
                          return const Icon(
                            Icons.place,
                            size: 42,
                            color: AppColors.primary,
                          );
                        },
                      ),
              );
            },
          ),

          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  place.nombre,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${place.distrito}, ${place.provincia}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textLight,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(
                      Icons.near_me,
                      color: AppColors.primary,
                      size: 18,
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

  Widget _emptyRouteCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: const Text(
        'Cuando haya atractivos turísticos cercanos, se generará un plan recomendado para visitar.',
        style: TextStyle(
          color: AppColors.textLight,
          height: 1.4,
        ),
      ),
    );
  }

  List<Widget> _buildTourismPlans() {
  final plans = <Widget>[];

  final planNames = [
    'Ruta natural cercana',
    'Recorrido recomendado',
    'Plan de aventura',
  ];

  final planIcons = [
    Icons.forest,
    Icons.route,
    Icons.hiking,
  ];

  for (int i = 0; i < recommendedPlaces.length; i += 3) {
    final group = recommendedPlaces.skip(i).take(3).toList();

    if (group.isEmpty || plans.length >= 3) break;

    plans.add(
      Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: _buildPlanCard(
          title: planNames[plans.length],
          places: group,
          icon: planIcons[plans.length],
        ),
      ),
    );
  }

  return plans;
}

Widget _buildPlanCard({
  required String title,
  required List<TouristPlaceModel> places,
  required IconData icon,
}) {
  final mainPlace = places.first;
  final distance = _distanceToPlace(mainPlace);

  final duration = places.length == 1
      ? '2h aprox.'
      : places.length == 2
          ? '4h aprox.'
          : '6h aprox.';

  return GestureDetector(
    onTap: () {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => TourismPlanDetailScreen(
        title: title,
        places: places,
        duration: duration,
        distance: distance,
      ),
    ),
  );
},
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(
              icon,
              color: AppColors.primary,
              size: 32,
            ),
          ),

          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                ...places.map(
                  (place) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.place,
                          size: 14,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            place.nombre,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.textLight,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                Row(
                  children: [
                    const Icon(
                      Icons.near_me,
                      size: 16,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 4),
                    Text('${distance.toStringAsFixed(1)} km'),

                    const SizedBox(width: 14),

                    const Icon(
                      Icons.access_time,
                      size: 16,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 4),
                    Text(duration),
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