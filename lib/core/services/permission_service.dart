import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  /// Requests all media access permissions needed for the import flow.
  /// Handles Android API level differences.
  Future<bool> requestMediaPermissions() async {
    final statuses = await [
      Permission.photos,
      Permission.videos,
    ].request();

    return statuses.values.every(
      (s) => s.isGranted || s.isLimited,
    );
  }

  /// Requests camera + microphone permissions.
  Future<bool> requestCameraPermissions() async {
    final statuses = await [
      Permission.camera,
      Permission.microphone,
    ].request();

    return statuses.values.every((s) => s.isGranted);
  }

  Future<bool> get isMediaPermissionGranted async {
    final photos = await Permission.photos.status;
    final videos = await Permission.videos.status;
    return (photos.isGranted || photos.isLimited) &&
        (videos.isGranted || videos.isLimited);
  }

  Future<bool> get isCameraPermissionGranted async {
    final camera = await Permission.camera.status;
    return camera.isGranted;
  }

  Future<void> openSettings() => openAppSettings();
}
