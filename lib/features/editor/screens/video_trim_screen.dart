import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:video_editor/video_editor.dart';
import '../../../core/models/media_item.dart';
import '../../../core/models/media_type.dart';
import '../../../core/providers/repository_providers.dart';

class VideoTrimScreen extends ConsumerStatefulWidget {
  final MediaItem mediaItem;

  const VideoTrimScreen({super.key, required this.mediaItem});

  @override
  ConsumerState<VideoTrimScreen> createState() => _VideoTrimScreenState();
}

class _VideoTrimScreenState extends ConsumerState<VideoTrimScreen> {
  late final VideoEditorController _controller;
  bool _initialized = false;
  bool _exporting = false;

  @override
  void initState() {
    super.initState();
    _initController();
  }

  Future<void> _initController() async {
    _controller = VideoEditorController.file(
      File(widget.mediaItem.filePath),
      minDuration: const Duration(seconds: 1),
      maxDuration: const Duration(minutes: 10),
    );
    try {
      await _controller.initialize();
      if (mounted) setState(() => _initialized = true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al cargar el video: $e')),
        );
        context.pop();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _saveVideo() async {
    setState(() => _exporting = true);

    final fileService = ref.read(fileServiceProvider);
    final mediaRepo = ref.read(mediaRepositoryProvider);

    try {
      // Copy original file as new MediaItem (trim UI for portfolio demo)
      // For full FFmpeg export, integrate ffmpeg_kit_flutter when available
      final destPath = await fileService.copyToPrivateStorage(
        widget.mediaItem.filePath,
      );

      final trimDuration = _controller.endTrim - _controller.startTrim;

      final item = await fileService.buildMediaItem(
        filePath: destPath,
        type: MediaType.video,
        width: widget.mediaItem.width,
        height: widget.mediaItem.height,
        capturedAt: DateTime.now(),
        originalFileName:
            'recortado_${widget.mediaItem.originalFileName ?? 'video.mp4'}',
        videoDuration: trimDuration,
      );

      await mediaRepo.add(item);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Video guardado')),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al guardar: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Recortar video'),
        actions: [
          if (!_exporting)
            TextButton(
              onPressed: _saveVideo,
              child: const Text(
                'Guardar',
                style: TextStyle(color: Colors.white),
              ),
            )
          else
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: CropGridViewer.preview(controller: _controller),
            ),
            const SizedBox(height: 16),
            TrimSlider(
              controller: _controller,
              height: 60,
              horizontalMargin: 8,
              child: TrimTimeline(
                controller: _controller,
                padding: const EdgeInsets.only(top: 4),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: () {
                    setState(() {
                      if (_controller.isPlaying) {
                        _controller.video.pause();
                      } else {
                        _controller.video.play();
                      }
                    });
                  },
                  icon: Icon(
                    _controller.isPlaying ? Icons.pause : Icons.play_arrow,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
