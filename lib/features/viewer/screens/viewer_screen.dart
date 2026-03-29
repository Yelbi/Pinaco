import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:video_player/video_player.dart';
import '../../../core/models/media_item.dart';
import '../../../core/models/media_type.dart';
import '../../../core/providers/repository_providers.dart';
import '../../../core/router/route_names.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/utils/media_utils.dart';
import '../providers/viewer_provider.dart';

class ViewerScreen extends ConsumerStatefulWidget {
  final List<String> mediaIds;
  final int initialIndex;

  const ViewerScreen({
    super.key,
    required this.mediaIds,
    required this.initialIndex,
  });

  @override
  ConsumerState<ViewerScreen> createState() => _ViewerScreenState();
}

class _ViewerScreenState extends ConsumerState<ViewerScreen> {
  late final PageController _pageController;
  List<MediaItem?> _items = [];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: widget.initialIndex);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _loadItems();
  }

  Future<void> _loadItems() async {
    final repo = ref.read(mediaRepositoryProvider);
    final items = await Future.wait(
      widget.mediaIds.map((id) => repo.getById(id)),
    );
    if (mounted) setState(() => _items = items);
  }

  @override
  void dispose() {
    _pageController.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewerState = ref.watch(viewerProvider(widget.initialIndex));
    final currentIndex = viewerState.currentIndex;
    final overlayVisible = viewerState.overlayVisible;

    if (_items.isEmpty) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final currentItem = _items[currentIndex];

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: () =>
            ref.read(viewerProvider(widget.initialIndex).notifier).toggleOverlay(),
        child: Stack(
          children: [
            PhotoViewGallery.builder(
              pageController: _pageController,
              itemCount: _items.length,
              onPageChanged: (index) {
                ref
                    .read(viewerProvider(widget.initialIndex).notifier)
                    .goToIndex(index);
              },
              builder: (context, index) {
                final item = _items[index];
                if (item == null) {
                  return PhotoViewGalleryPageOptions(
                    imageProvider:
                        const AssetImage('assets/placeholders/broken.png'),
                  );
                }
                if (item.type == MediaType.video) {
                  return PhotoViewGalleryPageOptions.customChild(
                    child: _VideoPage(item: item),
                    minScale: PhotoViewComputedScale.contained,
                    maxScale: PhotoViewComputedScale.contained,
                  );
                }
                return PhotoViewGalleryPageOptions(
                  imageProvider: FileImage(File(item.filePath)),
                  minScale: PhotoViewComputedScale.contained,
                  maxScale: PhotoViewComputedScale.covered * 4,
                  heroAttributes: PhotoViewHeroAttributes(tag: item.id),
                );
              },
              backgroundDecoration: const BoxDecoration(color: Colors.black),
            ),
            AnimatedOpacity(
              opacity: overlayVisible ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 200),
              child: IgnorePointer(
                ignoring: !overlayVisible,
                child: _ViewerOverlay(
                  item: currentItem,
                  onBack: () => context.pop(),
                  onEdit: currentItem != null
                      ? () => _openEditor(currentItem)
                      : null,
                  onDelete: currentItem != null
                      ? () => _deleteItem(currentItem)
                      : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openEditor(MediaItem item) {
    if (item.type == MediaType.photo) {
      context.pushNamed(RouteNames.imageEditor, extra: item);
    } else {
      context.pushNamed(RouteNames.videoTrim, extra: item);
    }
  }

  Future<void> _deleteItem(MediaItem item) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar'),
        content: const Text('¿Eliminar este elemento permanentemente?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
                backgroundColor: Theme.of(ctx).colorScheme.error),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      await ref.read(mediaRepositoryProvider).delete(item);
      if (mounted) context.pop();
    }
  }
}

class _ViewerOverlay extends StatelessWidget {
  final MediaItem? item;
  final VoidCallback onBack;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const _ViewerOverlay({
    required this.item,
    required this.onBack,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Top bar
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.black54, Colors.transparent],
            ),
          ),
          child: SafeArea(
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: onBack,
                ),
                const Spacer(),
                if (onEdit != null)
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, color: Colors.white),
                    onPressed: onEdit,
                    tooltip: 'Editar',
                  ),
                if (onDelete != null)
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.white),
                    onPressed: onDelete,
                    tooltip: 'Eliminar',
                  ),
              ],
            ),
          ),
        ),
        const Spacer(),
        // Bottom info bar
        if (item != null)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [Colors.black54, Colors.transparent],
              ),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (item!.originalFileName != null)
                    Text(
                      item!.originalFileName!,
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w600),
                    ),
                  const SizedBox(height: 4),
                  Text(
                    PinacoDateUtils.formatDateTime(item!.capturedAt),
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  Text(
                    '${MediaUtils.formatResolution(item!.width, item!.height)} · ${MediaUtils.formatFileSize(item!.fileSizeBytes)}',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _VideoPage extends StatefulWidget {
  final MediaItem item;

  const _VideoPage({required this.item});

  @override
  State<_VideoPage> createState() => _VideoPageState();
}

class _VideoPageState extends State<_VideoPage> {
  late final VideoPlayerController _controller;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _controller =
        VideoPlayerController.file(File(widget.item.filePath))
          ..initialize().then((_) {
            if (mounted) {
              setState(() => _initialized = true);
              _controller.play();
              _controller.setLooping(true);
            }
          });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized) {
      return const Center(
          child: CircularProgressIndicator(color: Colors.white));
    }
    return Center(
      child: AspectRatio(
        aspectRatio: _controller.value.aspectRatio,
        child: Stack(
          alignment: Alignment.center,
          children: [
            VideoPlayer(_controller),
            GestureDetector(
              onTap: () {
                setState(() {
                  if (_controller.value.isPlaying) {
                    _controller.pause();
                  } else {
                    _controller.play();
                  }
                });
              },
              child: AnimatedOpacity(
                opacity: _controller.value.isPlaying ? 0.0 : 1.0,
                duration: const Duration(milliseconds: 300),
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: const BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.play_arrow,
                      color: Colors.white, size: 40),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
