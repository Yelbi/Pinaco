import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pro_image_editor/pro_image_editor.dart';
import '../../../core/models/media_item.dart';
import '../../../core/providers/repository_providers.dart';

class ImageEditorScreen extends ConsumerWidget {
  final MediaItem mediaItem;

  const ImageEditorScreen({super.key, required this.mediaItem});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ProImageEditor.file(
      File(mediaItem.filePath),
      callbacks: ProImageEditorCallbacks(
        onImageEditingComplete: (bytes) async {
          final fileService = ref.read(fileServiceProvider);
          final mediaRepo = ref.read(mediaRepositoryProvider);

          final newItem = await fileService.saveEditedImage(
            bytes: bytes,
            width: mediaItem.width,
            height: mediaItem.height,
            originalFileName: mediaItem.originalFileName,
          );
          await mediaRepo.add(newItem);

          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Imagen editada guardada'),
                duration: Duration(seconds: 2),
              ),
            );
            context.pop();
          }
        },
      ),
    );
  }
}
