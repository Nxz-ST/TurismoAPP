import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/services/location_service.dart';

import '../../../core/services/runpod_ai_service.dart';
import '../../../core/services/report_place_service.dart';

class RegisterPlaceScreen extends StatefulWidget {
  const RegisterPlaceScreen({super.key});

  @override
  State<RegisterPlaceScreen> createState() => _RegisterPlaceScreenState();
}

class _RegisterPlaceScreenState extends State<RegisterPlaceScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  final RunpodAiService _runpodAiService = RunpodAiService();

  final ReportPlaceService _reportPlaceService = ReportPlaceService();

  String? aiEstado;
  String? aiMotivoDecision;
  double? aiScoreTotal;
  bool isSavingReport = false;

  File? selectedImage;
  Position? currentPosition;
  ImageSource? selectedSource;

  bool isGettingLocation = true;
  bool isAnalyzingImage = false;
  bool imageAccepted = false;

  String? aiCategory;
  double? aiConfidence;
  String? aiMessage;

  @override
  void initState() {
    super.initState();
    _loadLocation();
  }

  Future<void> _loadLocation() async {
    try {
      final position = await LocationService.getCurrentLocation();

      setState(() {
        currentPosition = position;
        isGettingLocation = false;
      });
    } catch (e) {
      setState(() {
        isGettingLocation = false;
      });
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();

    final pickedFile = await picker.pickImage(
      source: source,
      imageQuality: 15,
      maxWidth: 384,
      maxHeight: 384,
    );

    if (pickedFile == null) return;

    setState(() {
      selectedImage = File(pickedFile.path);
      selectedSource = source;
      isAnalyzingImage = true;
      imageAccepted = false;
      aiCategory = null;
      aiConfidence = null;
      aiMessage = 'Analizando imagen con IA...';
    });

    await _analyzeImageWithRunpod();
  }

Future<void> _analyzeImageWithRunpod() async {
  if (selectedImage == null) return;

  try {
    final result = await _runpodAiService.predictImage(
      imageFile: selectedImage!,
      lat: currentPosition?.latitude ?? 0,
      lon: currentPosition?.longitude ?? 0,
      alt: currentPosition?.altitude ?? 0,
    );

    print('========== RUNPOD ==========');
    print(result);
    print('============================');

    if (!mounted) return;

final estado = result['estado']?.toString() ?? 'CASO_DUDOSO';

final motivoDecision =
    result['motivo_decision']?.toString() ?? 'Sin motivo registrado';

final categoria =
    result['clase_final_gis']?.toString() ??
    result['clasificacion_modelo']?.toString() ??
    result['mejor_clase_visual']?.toString() ??
    'No determinada';

final confianza = double.tryParse(
      result['confianza_modelo']?.toString() ??
          result['score_total']?.toString() ??
          '0',
    ) ??
    0;

final scoreTotal = double.tryParse(
      result['score_total']?.toString() ?? '0',
    ) ??
    0;

String titulo;
String detalle;
bool aceptado = false;

switch (estado) {
  case 'LUGAR_REGISTRADO':
    titulo = 'Lugar ya registrado';
    detalle =
        'Coincide con: ${result['lugar_registrado']?['nombre'] ?? 'un atractivo registrado'}';
    aceptado = false;
    break;

  case 'POSIBLE_NUEVO_ATRACTIVO':
  case 'POSIBLE_NUEVO_LUGAR':
    titulo = 'Posible nuevo atractivo turístico';
    detalle = motivoDecision;
    aceptado = true;
    break;

  case 'CASO_DUDOSO':
    titulo = 'Caso dudoso';
    detalle = motivoDecision;
    aceptado = false;
    break;

  case 'IMAGEN_NO_VALIDA':
  case 'NO_TURISTICO':
    titulo = 'Imagen no válida';
    detalle = motivoDecision;
    aceptado = false;
    break;

  default:
    titulo = 'Pendiente de revisión';
    detalle = motivoDecision;
    aceptado = false;
}

    setState(() {
      isAnalyzingImage = false;
      imageAccepted = aceptado;

      aiCategory = categoria;
      aiConfidence = confianza / 100;

      aiEstado = estado;
      aiMotivoDecision = motivoDecision;
      aiScoreTotal = scoreTotal;

      aiMessage = '$titulo\n$detalle';
    });
  } catch (e) {
    if (!mounted) return;

    setState(() {
      isAnalyzingImage = false;
      imageAccepted = false;
      aiCategory = null;
      aiConfidence = null;
      aiMessage =
          'Error al analizar: $e';
    });

    print('ERROR RUNPOD: $e');
  }
}

  bool get canSubmit {
    return nameController.text.trim().isNotEmpty &&
        selectedImage != null &&
        currentPosition != null &&
        imageAccepted;
  }

  Future<void> _submitReport() async {
  if (!canSubmit || selectedImage == null || currentPosition == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Completa el nombre, imagen válida y ubicación.'),
      ),
    );
    return;
  }

  try {
    setState(() {
      isSavingReport = true;
    });

    final fotoUrl = await _reportPlaceService.uploadImage(selectedImage!);

    await _reportPlaceService.saveReport(
      nombre: nameController.text.trim(),
      descripcion: descriptionController.text.trim(),
      latitud: currentPosition!.latitude,
      longitud: currentPosition!.longitude,
      altitud: currentPosition!.altitude,
      fotoUrl: fotoUrl,
      estadoIa: aiEstado ?? 'SIN_ESTADO',
      categoriaIa: aiCategory ?? 'Sin categoría',
      confianzaIa: aiConfidence ?? 0,
      motivoDecision: aiMotivoDecision ?? 'Sin motivo registrado',
      scoreTotal: aiScoreTotal ?? 0,
    );

    if (!mounted) return;

    setState(() {
      isSavingReport = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Reporte enviado correctamente a revisión.'),
      ),
    );

    Navigator.pop(context);
  } catch (e) {
    if (!mounted) return;

    setState(() {
      isSavingReport = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Error al guardar reporte: $e'),
      ),
    );
  }
}

  LatLng get _currentLatLng {
    return LatLng(
      currentPosition?.latitude ?? -12.0464,
      currentPosition?.longitude ?? -77.0428,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        foregroundColor: AppColors.textDark,
        title: const Text(
          'Registrar atractivo',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionTitle('Datos básicos'),
            const SizedBox(height: 14),

            _inputField(
              controller: nameController,
              hint: 'Nombre del lugar',
              icon: Icons.place,
            ),

            const SizedBox(height: 14),

            _inputField(
              controller: descriptionController,
              hint: 'Descripción breve opcional',
              icon: Icons.notes,
              maxLines: 3,
            ),

            const SizedBox(height: 28),

            _sectionTitle('Ubicación del reporte'),
            const SizedBox(height: 14),
            _locationMapCard(),

            const SizedBox(height: 28),

            _sectionTitle('Evidencia fotográfica'),
            const SizedBox(height: 14),
            _imageCard(),

            const SizedBox(height: 14),

            Row(
              children: [
                Expanded(
                  child: _actionButton(
                    icon: Icons.camera_alt,
                    label: 'Tomar foto',
                    onTap: () => _pickImage(ImageSource.camera),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _actionButton(
                    icon: Icons.photo,
                    label: 'Galería',
                    onTap: () => _pickImage(ImageSource.gallery),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 28),

            _sectionTitle('Resultado del análisis'),
            const SizedBox(height: 14),
            _aiResultCard(),

            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              height: 58,
              child: ElevatedButton.icon(
                onPressed: canSubmit && !isSavingReport ? _submitReport : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  disabledBackgroundColor: Colors.grey.shade300,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                icon: const Icon(Icons.send, color: Colors.white),
                label: Text(
                  isSavingReport ? 'Enviando...' : 'Enviar reporte',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 21,
        fontWeight: FontWeight.bold,
        color: AppColors.textDark,
      ),
    );
  }

  Widget _inputField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: AppColors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _locationMapCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: isGettingLocation
          ? const Row(
              children: [
                CircularProgressIndicator(),
                SizedBox(width: 14),
                Text('Obteniendo ubicación...'),
              ],
            )
          : currentPosition == null
              ? const Text(
                  'No se pudo obtener la ubicación.',
                  style: TextStyle(color: AppColors.textLight),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.my_location, color: AppColors.primary),
                        SizedBox(width: 8),
                        Text(
                          'Ubicación actual asociada al reporte',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: SizedBox(
                        height: 180,
                        child: GoogleMap(
                          initialCameraPosition: CameraPosition(
                            target: _currentLatLng,
                            zoom: 16,
                          ),
                          markers: {
                            Marker(
                              markerId: const MarkerId('report_location'),
                              position: _currentLatLng,
                              infoWindow: const InfoWindow(
                                title: 'Ubicación del reporte',
                              ),
                            ),
                          },
                          zoomControlsEnabled: false,
                          myLocationButtonEnabled: false,
                          myLocationEnabled: false,
                          scrollGesturesEnabled: false,
                          rotateGesturesEnabled: false,
                          tiltGesturesEnabled: false,
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      selectedSource == ImageSource.gallery
                          ? 'Nota: la imagen fue seleccionada desde galería. La ubicación registrada será la ubicación actual del dispositivo.'
                          : 'La ubicación fue capturada desde el dispositivo al momento del registro.',
                      style: const TextStyle(
                        color: AppColors.textLight,
                        height: 1.4,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _imageCard() {
    return Container(
      width: double.infinity,
      height: 230,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: selectedImage == null
          ? const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.add_a_photo,
                  size: 64,
                  color: AppColors.primary,
                ),
                SizedBox(height: 12),
                Text(
                  'Agrega una foto del posible atractivo',
                  style: TextStyle(color: AppColors.textLight),
                ),
              ],
            )
          : ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Image.file(
                selectedImage!,
                width: double.infinity,
                height: 230,
                fit: BoxFit.cover,
              ),
            ),
    );
  }

  Widget _actionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppColors.primary),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _aiResultCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: selectedImage == null
          ? const Text(
              'Sube o toma una imagen para iniciar el análisis automático.',
              style: TextStyle(
                color: AppColors.textLight,
                height: 1.4,
              ),
            )
          : isAnalyzingImage
              ? const Row(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        'Analizando imagen con el modelo IA...',
                        style: TextStyle(color: AppColors.textLight),
                      ),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          imageAccepted
                              ? Icons.check_circle
                              : Icons.warning,
                          color: imageAccepted ? Colors.green : Colors.orange,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            aiMessage ?? 'Sin resultado.',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),

                    if (imageAccepted) ...[
                      const SizedBox(height: 16),
                      Text(
                        'Categoría sugerida: $aiCategory',
                        style: const TextStyle(
                          color: AppColors.textDark,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Confianza: ${(aiConfidence! * 100).toStringAsFixed(0)}%',
                        style: const TextStyle(
                          color: AppColors.textLight,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Estado: Pendiente de revisión por un validador.',
                        style: TextStyle(color: AppColors.textLight),
                      ),
                    ],
                  ],
                ),
    );
  }
}