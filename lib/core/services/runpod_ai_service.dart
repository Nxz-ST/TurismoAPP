import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

class RunpodAiService {
  static const String baseUrl =
      'https://bjkiuc8r7eigty-8000.proxy.runpod.net';

Future<Map<String, dynamic>> predictImage({
  required File imageFile,
  required double lat,
  required double lon,
  required double alt,
}) async {
  final uri = Uri.parse('$baseUrl/predict');

  final request = http.MultipartRequest('POST', uri);

  request.files.add(
    await http.MultipartFile.fromPath(
      'file',
      imageFile.path,
    ),
  );

  request.fields['lat'] = lat.toString();
  request.fields['lon'] = lon.toString();
  request.fields['alt'] = alt.toString();

  print('========== ENVÍO A RUNPOD ==========');
  print('Imagen: ${imageFile.path}');
  print('Lat: $lat');
  print('Lon: $lon');
  print('Alt: $alt');

  final streamedResponse = await request.send().timeout(
    const Duration(seconds: 180),
  );

  final responseBody =
      await streamedResponse.stream.bytesToString();

  print('========== RESPUESTA RUNPOD ==========');
  print('STATUS CODE: ${streamedResponse.statusCode}');
  print('BODY CRUDO:');
  print(responseBody);

  if (responseBody.trim().startsWith('<!DOCTYPE html>') ||
      responseBody.contains('Waiting for service to respond')) {
    throw Exception(
      'RunPod aún está iniciando. Espera unos segundos e intenta nuevamente.',
    );
  }

  if (streamedResponse.statusCode != 200) {
    throw Exception('Error RunPod: $responseBody');
  }

  final result = jsonDecode(responseBody);

  const encoder = JsonEncoder.withIndent('  ');

  print('========== JSON FORMATEADO ==========');
  print(encoder.convert(result));
  print('=====================================');

  return result;
}
}