import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class SuggestedRoutesScreen extends StatelessWidget {
  const SuggestedRoutesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        title: const Text(
          'Rutas sugeridas',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),

        children: [

          _buildRouteCard(
            'Ruta Natural',
            'Catarata • Mirador • Laguna',
            '12 km',
            '2h aprox.',
            Icons.forest,
          ),

          const SizedBox(height: 18),

          _buildRouteCard(
            'Ruta Cultural',
            'Plaza • Museo • Iglesia',
            '6 km',
            '1h 20 min',
            Icons.account_balance,
          ),

          const SizedBox(height: 18),

          _buildRouteCard(
            'Ruta Gastronómica',
            'Café • Restaurante • Mercado',
            '4 km',
            '55 min',
            Icons.restaurant,
          ),

          const SizedBox(height: 18),

          _buildRouteCard(
            'Ruta Aventura',
            'Trekking • Mirador • Río',
            '18 km',
            '4h',
            Icons.hiking,
          ),
        ],
      ),
    );
  }

  Widget _buildRouteCard(
    String title,
    String places,
    String distance,
    String duration,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
      ),

      child: Row(
        children: [

          Container(
            width: 74,
            height: 74,

            decoration: BoxDecoration(
              color:
                  AppColors.primary.withOpacity(0.1),

              borderRadius:
                  BorderRadius.circular(20),
            ),

            child: Icon(
              icon,
              color: AppColors.primary,
              size: 36,
            ),
          ),

          const SizedBox(width: 18),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [

                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  places,
                  style: const TextStyle(
                    color: AppColors.textLight,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 12),

                Row(
                  children: [

                    const Icon(
                      Icons.near_me,
                      size: 16,
                      color: AppColors.primary,
                    ),

                    const SizedBox(width: 4),

                    Text(distance),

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

                const SizedBox(height: 14),

                SizedBox(
                  width: 120,
                  height: 38,

                  child: ElevatedButton(
                    onPressed: () {},

                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          AppColors.primary,

                      foregroundColor:
                          AppColors.white,

                      shape:
                          RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(14),
                      ),
                    ),

                    child: const Text(
                      'Ver ruta',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}