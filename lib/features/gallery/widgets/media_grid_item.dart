import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../../core/models/media_item.dart';
import '../../../core/models/media_type.dart';
import '../../../core/utils/media_utils.dart';

class MediaGridItem extends StatelessWidget {
  final MediaItem item;
  final bool isSelected;
  final bool selectionMode;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const MediaGridItem({
    super.key,
    required this.item,
    required this.onTap,
    required this.onLongPress,
    this.isSelected = false,
    this.selectionMode = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Stack(
        fit: StackFit.expand,
        children: [
          _ThumbnailImage(path: item.thumbnailPath),
          if (item.type == MediaType.video) _VideoIndicator(item: item),
          if (selectionMode) _SelectionOverlay(isSelected: isSelected),
        ],
      ),
    );
  }
}

class _ThumbnailImage extends StatelessWidget {
  final String path;

  const _ThumbnailImage({required this.path});

  @override
  Widget build(BuildContext context) {
    final file = File(path);
    return Image.file(
      file,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(
        color: Colors.grey[800],
        child: const Icon(Icons.broken_image_outlined, color: Colors.white54),
      ),
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded || frame != null) return child;
        return Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: Container(color: Colors.grey[300]),
        );
      },
    );
  }
}

class _VideoIndicator extends StatelessWidget {
  final MediaItem item;

  const _VideoIndicator({required this.item});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 4,
      left: 4,
      right: 4,
      child: Row(
        children: [
          const Icon(
            Icons.play_circle_outline,
            color: Colors.white,
            size: 16,
            shadows: [Shadow(color: Colors.black54, blurRadius: 4)],
          ),
          const SizedBox(width: 4),
          if (item.videoDuration != null)
            Text(
              MediaUtils.formatDuration(item.videoDuration!),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                shadows: [Shadow(color: Colors.black54, blurRadius: 4)],
              ),
            ),
        ],
      ),
    );
  }
}

class _SelectionOverlay extends StatelessWidget {
  final bool isSelected;

  const _SelectionOverlay({required this.isSelected});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      decoration: BoxDecoration(
        color: isSelected ? color.withValues(alpha: 0.4) : Colors.transparent,
        border: isSelected ? Border.all(color: color, width: 3) : null,
      ),
      child: isSelected
          ? Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: CircleAvatar(
                  radius: 10,
                  backgroundColor: color,
                  child: const Icon(Icons.check, size: 12, color: Colors.white),
                ),
              ),
            )
          : const Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: EdgeInsets.all(4),
                child: CircleAvatar(
                  radius: 10,
                  backgroundColor: Colors.black38,
                  child: SizedBox.shrink(),
                ),
              ),
            ),
    );
  }
}
