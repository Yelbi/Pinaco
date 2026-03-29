import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/models/media_item.dart';
import '../../../core/providers/repository_providers.dart';
import '../../../core/providers/settings_provider.dart';
import '../../../core/router/route_names.dart';
import '../../../core/router/app_router.dart';
import '../../gallery/widgets/media_grid_item.dart';

final _albumMediaProvider =
    StreamProvider.family<List<MediaItem>, String>((ref, albumId) {
  return ref
      .watch(mediaRepositoryProvider)
      .watchAllMedia(albumId: albumId);
});

class AlbumDetailScreen extends ConsumerStatefulWidget {
  final String albumId;

  const AlbumDetailScreen({super.key, required this.albumId});

  @override
  ConsumerState<AlbumDetailScreen> createState() => _AlbumDetailScreenState();
}

class _AlbumDetailScreenState extends ConsumerState<AlbumDetailScreen> {
  final Set<String> _selectedIds = {};
  bool _selectionMode = false;

  void _toggleSelection(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
        if (_selectedIds.isEmpty) _selectionMode = false;
      } else {
        _selectedIds.add(id);
      }
    });
  }

  void _enterSelection(String id) {
    setState(() {
      _selectionMode = true;
      _selectedIds.add(id);
    });
  }

  void _exitSelection() {
    setState(() {
      _selectionMode = false;
      _selectedIds.clear();
    });
  }

  Future<void> _removeSelected(List<MediaItem> items) async {
    final repo = ref.read(albumRepositoryProvider);
    for (final id in _selectedIds) {
      await repo.removeMedia(id, widget.albumId);
    }
    _exitSelection();
  }

  @override
  Widget build(BuildContext context) {
    final mediaAsync = ref.watch(_albumMediaProvider(widget.albumId));
    final columns = ref.watch(settingsProvider).gridColumnCount;

    return Scaffold(
      appBar: _selectionMode
          ? AppBar(
              leading: IconButton(
                icon: const Icon(Icons.close),
                onPressed: _exitSelection,
              ),
              title: Text('${_selectedIds.length} seleccionado(s)'),
              actions: [
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline),
                  tooltip: 'Quitar del álbum',
                  onPressed: () =>
                      _removeSelected(mediaAsync.value ?? []),
                ),
              ],
            )
          : AppBar(
              title: Text(_albumTitle(mediaAsync)),
            ),
      body: mediaAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (items) {
          if (items.isEmpty) {
            return const Center(child: Text('Álbum vacío'));
          }
          return GridView.builder(
            padding: const EdgeInsets.all(2),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              mainAxisSpacing: 2,
              crossAxisSpacing: 2,
            ),
            itemCount: items.length,
            itemBuilder: (context, index) => MediaGridItem(
              item: items[index],
              isSelected: _selectedIds.contains(items[index].id),
              selectionMode: _selectionMode,
              onTap: () {
                if (_selectionMode) {
                  _toggleSelection(items[index].id);
                } else {
                  context.pushNamed(
                    RouteNames.viewer,
                    extra: ViewerArgs(
                      mediaIds: items.map((m) => m.id).toList(),
                      initialIndex: index,
                    ),
                  );
                }
              },
              onLongPress: () => _enterSelection(items[index].id),
            ),
          );
        },
      ),
    );
  }

  String _albumTitle(AsyncValue<List<MediaItem>> mediaAsync) {
    final count = mediaAsync.value?.length ?? 0;
    return '$count ${count == 1 ? 'elemento' : 'elementos'}';
  }
}
