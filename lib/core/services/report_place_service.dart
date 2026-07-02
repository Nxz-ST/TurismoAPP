import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';

class ReportPlaceService {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<String> uploadImage(File imageFile) async {
    final fileName =
        'reporte_${DateTime.now().millisecondsSinceEpoch}.jpg';

    final path = 'imagenes/$fileName';

    await _supabase.storage
        .from('reportes-turisticos')
        .upload(path, imageFile);

    return _supabase.storage
        .from('reportes-turisticos')
        .getPublicUrl(path);
  }

  Future<void> saveReport({
    required String nombre,
    required String descripcion,
    required double latitud,
    required double longitud,
    required double altitud,
    required String fotoUrl,
    required String estadoIa,
    required String categoriaIa,
    required double confianzaIa,
    required String motivoDecision,
    required double scoreTotal,
  }) async {
    await _supabase.from('lugares_reportados').insert({
      'nombre': nombre,
      'descripcion': descripcion,
      'latitud': latitud,
      'longitud': longitud,
      'altitud': altitud,
      'foto_url': fotoUrl,
      'estado_ia': estadoIa,
      'categoria_ia': categoriaIa,
      'confianza_ia': confianzaIa,
      'motivo_decision': motivoDecision,
      'score_total': scoreTotal,
      'estado_validacion': 'pendiente_revision',
    });
  }

  Future<List<Map<String, dynamic>>> obtenerReportesCercanos({
    required double latitud,
    required double longitud,
    double radio = 10000,
  }) async {
    final response = await _supabase.rpc(
      'obtener_reportes_cercanos',
      params: {
        'lat_usuario': latitud,
        'lng_usuario': longitud,
        'radio_metros': radio,
      },
    );

    return List<Map<String, dynamic>>.from(response);
  }
}