import 'dart:convert';
import 'package:http/http.dart' as http;

class GooglePlacesService {
  static const String _apiKey = 'AIzaSyAMAxOrVf9dRDoSgng7QC4dd7oRsd9BTUI';

  Future<List<Map<String, dynamic>>> getNearbyPlaces({
    required double lat,
    required double lng,
    required String type,
    double radius = 1500,
  }) async {
    final url = Uri.parse(
      'https://places.googleapis.com/v1/places:searchNearby',
    );

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'X-Goog-Api-Key': _apiKey,
        'X-Goog-FieldMask':
            'places.id,places.displayName,places.formattedAddress,places.location,places.rating,places.types,places.photos',
      },
      body: jsonEncode({
        'includedTypes': [type],
        'maxResultCount': 10,
        'locationRestriction': {
          'circle': {
            'center': {
              'latitude': lat,
              'longitude': lng,
            },
            'radius': radius,
          }
        }
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Error Google Places: ${response.body}');
    }

    final data = jsonDecode(response.body);
    return List<Map<String, dynamic>>.from(data['places'] ?? []);
  }

  String? getPhotoUrl(Map<String, dynamic> place) {
    final photos = place['photos'];

    if (photos == null || photos is! List || photos.isEmpty) {
      return null;
    }

    final photoName = photos.first['name'];

    if (photoName == null) return null;

    return 'https://places.googleapis.com/v1/$photoName/media'
        '?maxWidthPx=400'
        '&maxHeightPx=400'
        '&key=$_apiKey';
  }
  Future<String?> getTouristPhotoUrl({
  required String name,
  required double lat,
  required double lng,
}) async {
  final url = Uri.parse(
    'https://places.googleapis.com/v1/places:searchText',
  );

  final response = await http.post(
    url,
    headers: {
      'Content-Type': 'application/json',
      'X-Goog-Api-Key': _apiKey,
      'X-Goog-FieldMask':
          'places.id,places.displayName,places.location,places.photos',
    },
    body: jsonEncode({
      'textQuery': name,
      'maxResultCount': 1,
      'locationBias': {
        'circle': {
          'center': {
            'latitude': lat,
            'longitude': lng,
          },
          'radius': 5000,
        }
      }
    }),
  );

  if (response.statusCode != 200) {
    return null;
  }

  final data = jsonDecode(response.body);
  final places = data['places'];

  if (places == null || places is! List || places.isEmpty) {
    return null;
  }

  final photos = places.first['photos'];

  if (photos == null || photos is! List || photos.isEmpty) {
    return null;
  }

  final photoName = photos.first['name'];

  if (photoName == null) return null;

  return 'https://places.googleapis.com/v1/$photoName/media'
      '?maxWidthPx=800'
      '&maxHeightPx=600'
      '&key=$_apiKey';
}
}
