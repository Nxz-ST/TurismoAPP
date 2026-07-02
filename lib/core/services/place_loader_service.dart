import 'dart:convert';
import 'package:flutter/services.dart';

import '../../features/places/models/tourist_place_model.dart';

class PlaceLoaderService {

  static Future<List<TouristPlaceModel>>
      loadPlaces() async {

    // Lee JSON
    final String response =
        await rootBundle.loadString(
      'assets/data/lugares_turisticos.json',
    );

    // Decodifica JSON
    final List<dynamic> data =
        json.decode(response);

    // Convierte a modelos
    return data
        .map(
          (json) =>
              TouristPlaceModel.fromJson(json),
        )
        .toList();
  }
}