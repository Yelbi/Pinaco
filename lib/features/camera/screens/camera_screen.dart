import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/models/media_type.dart';
import '../../../core/providers/repository_providers.dart';

class CameraScreen extends ConsumerStatefulWidget {
  const CameraScreen({super.key});

  @override
  ConsumerState<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends ConsumerState<CameraScreen>
    with WidgetsBindingObserver {
  CameraController? _controller;
  bool _isRecording = false;
  bool _isFrontCamera = false;
  FlashMode _flashMode = FlashMode.auto;
  bool _isVideo = false;
  List<CameraDescription> _cameras = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initCamera();
  }

  Future<void> _initCamera() async {
    final granted =
        await ref.read(permissionServiceProvider).requestCameraPermissions();
    if (!granted) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Permiso de cámara denegado')),
        );
        context.pop();
      }
      return;
    }

    _cameras = await availableCameras();
    if (_cameras.isEmpty) {
      if (mounted) context.pop();
      return;
    }

    await _startController(_cameras[0]);
  }

  Future<void> _startController(CameraDescription camera) async {
    final controller = CameraController(
      camera,
      ResolutionPreset.high,
      enableAudio: true,
    );
    try {
      await controller.initialize();
      await controller.setFlashMode(_flashMode);
      if (mounted) {
        _controller?.dispose();
        setState(() => _controller = controller);
      } else {
        controller.dispose();
      }
    } catch (_) {
      controller.dispose();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_controller == null || !_controller!.value.isInitialized) return;
    if (state == AppLifecycleState.inactive) {
      _controller?.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _startController(_cameras[_isFrontCamera ? 1 : 0]);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _flipCamera() async {
    if (_cameras.length < 2) return;
    _isFrontCamera = !_isFrontCamera;
    await _startController(_cameras[_isFrontCamera ? 1 : 0]);
  }

  Future<void> _toggleFlash() async {
    final modes = [FlashMode.auto, FlashMode.always, FlashMode.off];
    final next = modes[(modes.indexOf(_flashMode) + 1) % modes.length];
    setState(() => _flashMode = next);
    await _controller?.setFlashMode(next);
  }

  Future<void> _capture() async {
    final ctrl = _controller;
    if (ctrl == null || !ctrl.value.isInitialized) return;

    if (_isVideo) {
      if (_isRecording) {
        final file = await ctrl.stopVideoRecording();
        setState(() => _isRecording = false);
        await _saveCapture(file.path, MediaType.video);
      } else {
        await ctrl.startVideoRecording();
        setState(() => _isRecording = true);
      }
    } else {
      final file = await ctrl.takePicture();
      await _saveCapture(file.path, MediaType.photo);
    }
  }

  Future<void> _saveCapture(String path, MediaType type) async {
    final fileService = ref.read(fileServiceProvider);
    final mediaRepo = ref.read(mediaRepositoryProvider);

    final destPath = await fileService.copyToPrivateStorage(path);
    // Delete temp file
    await File(path).delete().catchError((_) => File(path));

    final size = type == MediaType.photo
        ? await _getImageSize(destPath)
        : (1920, 1080);

    final item = await fileService.buildMediaItem(
      filePath: destPath,
      type: type,
      width: size.$1,
      height: size.$2,
      capturedAt: DateTime.now(),
    );
    await mediaRepo.add(item);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            type == MediaType.photo ? 'Foto guardada' : 'Video guardado',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<(int, int)> _getImageSize(String path) async {
    final data = await File(path).readAsBytes();
    final codec = await decodeImageFromList(data);
    return (codec.width, codec.height);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: _controller == null || !_controller!.value.isInitialized
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : Stack(
              fit: StackFit.expand,
              children: [
                Center(
                  child: CameraPreview(_controller!),
                ),
                _CameraControls(
                  isVideo: _isVideo,
                  isRecording: _isRecording,
                  flashMode: _flashMode,
                  onFlip: _flipCamera,
                  onFlash: _toggleFlash,
                  onCapture: _capture,
                  onToggleMode: () =>
                      setState(() => _isVideo = !_isVideo),
                  onClose: () => context.pop(),
                ),
              ],
            ),
    );
  }
}

class _CameraControls extends StatelessWidget {
  final bool isVideo;
  final bool isRecording;
  final FlashMode flashMode;
  final VoidCallback onFlip;
  final VoidCallback onFlash;
  final VoidCallback onCapture;
  final VoidCallback onToggleMode;
  final VoidCallback onClose;

  const _CameraControls({
    required this.isVideo,
    required this.isRecording,
    required this.flashMode,
    required this.onFlip,
    required this.onFlash,
    required this.onCapture,
    required this.onToggleMode,
    required this.onClose,
  });

  IconData get _flashIcon {
    switch (flashMode) {
      case FlashMode.always:
        return Icons.flash_on;
      case FlashMode.off:
        return Icons.flash_off;
      default:
        return Icons.flash_auto;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Top bar
        SafeArea(
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: onClose,
              ),
              const Spacer(),
              IconButton(
                icon: Icon(_flashIcon, color: Colors.white),
                onPressed: onFlash,
              ),
            ],
          ),
        ),
        const Spacer(),
        // Mode selector
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _ModeChip(
              label: 'Foto',
              selected: !isVideo,
              onTap: isVideo ? onToggleMode : null,
            ),
            const SizedBox(width: 16),
            _ModeChip(
              label: 'Video',
              selected: isVideo,
              onTap: !isVideo ? onToggleMode : null,
            ),
          ],
        ),
        const SizedBox(height: 24),
        // Bottom controls
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(width: 56), // placeholder for balance
                _CaptureButton(
                  isRecording: isRecording,
                  isVideo: isVideo,
                  onTap: onCapture,
                ),
                IconButton(
                  icon: const Icon(Icons.flip_camera_android,
                      color: Colors.white, size: 32),
                  onPressed: onFlip,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CaptureButton extends StatelessWidget {
  final bool isRecording;
  final bool isVideo;
  final VoidCallback onTap;

  const _CaptureButton({
    required this.isRecording,
    required this.isVideo,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: isRecording ? Colors.red : Colors.white,
            width: 4,
          ),
        ),
        padding: const EdgeInsets.all(6),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: isRecording ? Colors.red : Colors.white,
            borderRadius: isRecording
                ? BorderRadius.circular(6)
                : BorderRadius.circular(32),
          ),
        ),
      ),
    );
  }
}

class _ModeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  const _ModeChip({
    required this.label,
    required this.selected,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.black : Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
