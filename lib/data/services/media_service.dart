import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';

class MediaCaptureResult {
  final String photoPath;
  final double latitude;
  final double longitude;
  final DateTime timestamp;

  MediaCaptureResult({
    required this.photoPath,
    required this.latitude,
    required this.longitude,
    required this.timestamp,
  });
}

class MediaService {
  final ImagePicker _picker = ImagePicker();

  Future<MediaCaptureResult?> capturePhotoWithLocation() async {
    // 1. Obtenir la position GPS
    Position? position;
    try {
      position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );
    } catch (_) {
      position = null;
    }

    // 2. Prendre la photo
    final picked = await _picker.pickImage(source: ImageSource.camera);
    if (picked == null) return null;

    return MediaCaptureResult(
      photoPath: picked.path,
      latitude: position?.latitude ?? 0.0,
      longitude: position?.longitude ?? 0.0,
      timestamp: DateTime.now(),
    );
  }

  Future<String?> pickImageFromGallery() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    return picked?.path;
  }

  bool hasValidLocation(double lat, double lng) {
    return lat != 0.0 || lng != 0.0;
  }
}
