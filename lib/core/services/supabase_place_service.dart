import 'package:supabase_flutter/supabase_flutter.dart';

class SupabasePlaceService {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<List<Map<String, dynamic>>> obtenerLugaresCercanos({
    required double latitud,
    required double longitud,
    double radio = 10000,
  }) async {
    final response = await _supabase.rpc(
      'obtener_lugares_cercanos',
      params: {
        'lat_usuario': latitud,
        'lng_usuario': longitud,
        'radio_metros': radio,
      },
    );

    return (response as List)
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }
}