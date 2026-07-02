import 'dart:convert';
import 'package:http/http.dart' as http;

class GoogleRoutesService {
  static const String _apiKey = 'AIzaSyAMAxOrVf9dRDoSgng7QC4dd7oRsd9BTUI';

  Future<Map<String, dynamic>> getRoute({
    required double originLat,
    required double originLng,
    required double destinationLat,
    required double destinationLng,
  }) async {
    final url = Uri.parse(
      'https://routes.googleapis.com/directions/v2:computeRoutes',
    );

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'X-Goog-Api-Key': _apiKey,
        'X-Goog-FieldMask':
            'routes.duration,routes.distanceMeters,routes.polyline.encodedPolyline',
      },
      body: jsonEncode({
        'origin': {
          'location': {
            'latLng': {
              'latitude': originLat,
              'longitude': originLng,
            }
          }
        },
        'destination': {
          'location': {
            'latLng': {
              'latitude': destinationLat,
              'longitude': destinationLng,
            }
          }
        },
        'travelMode': 'DRIVE',
        'routingPreference': 'TRAFFIC_AWARE',
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Error Google Routes: ${response.body}');
    }

    final data = jsonDecode(response.body);

    if (data['routes'] == null || data['routes'].isEmpty) {
      throw Exception('No se encontró una ruta disponible');
    }

    return data['routes'][0];
  }
}