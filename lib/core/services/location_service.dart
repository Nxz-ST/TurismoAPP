import 'package:geolocator/geolocator.dart';

class LocationService {

  static Future<Position> getCurrentLocation() async {

    bool serviceEnabled;
    LocationPermission permission;

    // Verifica si GPS está activo
    serviceEnabled =
        await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      throw Exception('GPS desactivado');
    }

    // Verifica permisos
    permission =
        await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {

      permission =
          await Geolocator.requestPermission();

      if (permission ==
          LocationPermission.denied) {

        throw Exception(
          'Permiso denegado',
        );
      }
    }

    if (permission ==
        LocationPermission.deniedForever) {

      throw Exception(
        'Permisos bloqueados',
      );
    }

    // Obtiene ubicación actual
    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }
}