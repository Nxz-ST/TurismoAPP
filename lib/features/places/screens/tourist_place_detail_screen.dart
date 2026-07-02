import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../models/tourist_place_model.dart';

class TouristPlaceDetailScreen extends StatelessWidget {
  final TouristPlaceModel place;
  final double distance;

  const TouristPlaceDetailScreen({
    super.key,
    required this.place,
    required this.distance,
  });

  String _buildDescription() {
    if (place.descripcion.isNotEmpty) {
      return place.descripcion;
    }

    return 'No hay descripción disponible.';
  }

  bool _hasValue(String value) {
    return value.trim().isNotEmpty &&
        value.trim().toLowerCase() != 'null' &&
        value.trim().toLowerCase() != 'no disponible';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.arrow_back_ios_new),
                    ),
                  ),
                  const SizedBox(width: 18),
                  const Text(
                    'Detalle turístico',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              Container(
                height: 220,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: const Center(
                  child: Icon(
                    Icons.image,
                    size: 80,
                    color: AppColors.primary,
                  ),
                ),
              ),

              const SizedBox(height: 28),

              Text(
                place.nombre,
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  const Icon(
                    Icons.place,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${place.distrito}, ${place.provincia}, ${place.departamento}',
                      style: const TextStyle(
                        color: AppColors.textLight,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              Row(
                children: [
                  _infoCard(
                    Icons.category,
                    'Categoría',
                    place.categoria,
                  ),
                  const SizedBox(width: 14),
                  _infoCard(
                    Icons.near_me,
                    'Distancia',
                    '${distance.toStringAsFixed(1)} km',
                  ),
                ],
              ),

              const SizedBox(height: 28),

              const Text(
                'Descripción',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 14),

              Text(
                _buildDescription(),
                style: const TextStyle(
                  color: AppColors.textLight,
                  fontSize: 16,
                  height: 1.7,
                ),
              ),

              const SizedBox(height: 30),

              _buildDetailCard(
                Icons.confirmation_number,
                'Tipo de ingreso',
                place.tipoIngreso,
              ),

              _buildDetailCard(
                Icons.schedule,
                'Horario de visita',
                place.horarioVisita,
              ),

              _buildDetailCard(
                Icons.calendar_month,
                'Época recomendada',
                place.epocaVisita,
              ),

              _buildDetailCard(
                Icons.local_activity,
                'Actividades',
                place.actividades,
              ),

              _buildDetailCard(
                Icons.tips_and_updates,
                'Recomendaciones',
                place.recomendacionesVisita,
              ),

              const SizedBox(height: 8),

              const Text(
                'Tarifas',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 14),

              Row(
                children: [
                  _smallInfoCard(
                    'Adulto',
                    place.tarifaAdulto,
                  ),
                  const SizedBox(width: 10),
                  _smallInfoCard(
                    'Niño',
                    place.tarifaNino,
                  ),
                  const SizedBox(width: 10),
                  _smallInfoCard(
                    'Extranjero',
                    place.tarifaExtranjero,
                  ),
                ],
              ),

              const SizedBox(height: 32),

              const Text(
                'Coordenadas',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 14),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Latitud: ${place.latitud}'),
                    const SizedBox(height: 8),
                    Text('Longitud: ${place.longitud}'),
                    const SizedBox(height: 8),
                    Text('Altitud: ${place.altitud.toStringAsFixed(2)} m'),
                  ],
                ),
              ),

              const SizedBox(height: 34),

              SizedBox(
                width: double.infinity,
                height: 58,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  icon: const Icon(
                    Icons.map,
                    color: Colors.white,
                  ),
                  label: const Text(
                    'Ver en el mapa',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoCard(
    IconData icon,
    String title,
    String value,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: AppColors.primary,
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                color: AppColors.textLight,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailCard(
    IconData icon,
    String title,
    String value,
  ) {
    if (!_hasValue(value)) {
      return const SizedBox();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: AppColors.primary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    value,
                    style: const TextStyle(
                      color: AppColors.textLight,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _smallInfoCard(
    String title,
    String value,
  ) {
    final text = _hasValue(value) ? value : 'No disponible';

    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            Text(
              title,
              style: const TextStyle(
                color: AppColors.textLight,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}