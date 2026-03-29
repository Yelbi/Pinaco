import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/models/media_item.dart';
import '../../../core/models/app_settings.dart';
import '../../../core/providers/settings_provider.dart';
import '../../../core/providers/repository_providers.dart';
import '../../../core/router/route_names.dart';
import '../../../core/router/app_router.dart';
import '../../../core/utils/date_utils.dart';
import '../providers/gallery_provider.dart';
import '../providers/gallery_filter_provider.dart';
import '../widgets/media_grid_item.dart';

class GalleryScreen extends ConsumerStatefulWidget {
  const GalleryScreen({super.key});

  @override
  ConsumerState<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends ConsumerState<GalleryScreen> {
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

  Future<void> _deleteSelected(List<MediaItem> allItems) async {
    final confirmed = await _confirmDelete(context, _selectedIds.length);
    if (!confirmed) return;

    final repo = ref.read(mediaRepositoryProvider);
    final toDelete =
        allItems.where((m) => _selectedIds.contains(m.id)).toList();
    for (final item in toDelete) {
      await repo.delete(item);
    }
    _exitSelection();
  }

  Future<bool> _confirmDelete(BuildContext context, int count) async {
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Eliminar'),
            content: Text(
              'Se eliminarán $count ${count == 1 ? 'elemento' : 'elementos'} permanentemente.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: FilledButton.styleFrom(
                  backgroundColor: Theme.of(ctx).colorScheme.error,
                ),
                child: const Text('Eliminar'),
              ),
            ],
          ),
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    final mediaAsync = ref.watch(galleryMediaProvider);
    final filter = ref.watch(galleryFilterProvider);
    final settings = ref.watch(settingsProvider);
    final columns = settings.gridColumnCount;

    return Scaffold(
      appBar: _selectionMode
          ? _selectionAppBar(mediaAsync.value ?? [])
          : _normalAppBar(filter),
      body: mediaAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (items) {
          if (items.isEmpty) return _EmptyState(hasFilters: filter.hasActiveFilters);

          return _GalleryGrid(
            items: items,
            columns: columns,
            selectionMode: _selectionMode,
            selectedIds: _selectedIds,
            onTap: (item, index) {
              if (_selectionMode) {
                _toggleSelection(item.id);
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
            onLongPress: (item) => _enterSelection(item.id),
          );
        },
      ),
      floatingActionButton: !_selectionMode
          ? _GalleryFab(
              onCamera: () => context.pushNamed(RouteNames.camera),
              onImport: () => context.pushNamed(RouteNames.importMedia),
            )
          : null,
    );
  }

  AppBar _normalAppBar(GalleryFilter filter) {
    return AppBar(
      title: const Text('Pinaco'),
      actions: [
        if (filter.hasActiveFilters)
          IconButton(
            icon: const Icon(Icons.filter_list_off),
            tooltip: 'Limpiar filtros',
            onPressed: () => ref.read(galleryFilterProvider.notifier).reset(),
          ),
        _SortButton(),
      ],
    );
  }

  AppBar _selectionAppBar(List<MediaItem> items) {
    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.close),
        onPressed: _exitSelection,
      ),
      title: Text('${_selectedIds.length} seleccionado(s)'),
      actions: [
        IconButton(
          icon: const Icon(Icons.delete_outline),
          onPressed: () => _deleteSelected(items),
        ),
      ],
    );
  }
}

class _GalleryGrid extends StatelessWidget {
  final List<MediaItem> items;
  final int columns;
  final bool selectionMode;
  final Set<String> selectedIds;
  final void Function(MediaItem item, int index) onTap;
  final void Function(MediaItem item) onLongPress;

  const _GalleryGrid({
    required this.items,
    required this.columns,
    required this.selectionMode,
    required this.selectedIds,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    // Group items by date for headers
    final groups = <String, List<(int, MediaItem)>>{};
    for (int i = 0; i < items.length; i++) {
      final item = items[i];
      final key =
          '${item.capturedAt.year}-${item.capturedAt.month.toString().padLeft(2, '0')}-${item.capturedAt.day.toString().padLeft(2, '0')}';
      groups.putIfAbsent(key, () => []).add((i, item));
    }

    final sections = groups.entries.toList();

    return CustomScrollView(
      slivers: [
        for (final section in sections) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 16, 12, 6),
              child: Text(
                PinacoDateUtils.formatSectionHeader(
                    section.value.first.$2.capturedAt),
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
          ),
          SliverGrid(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final (globalIndex, item) = section.value[index];
                return MediaGridItem(
                  item: item,
                  isSelected: selectedIds.contains(item.id),
                  selectionMode: selectionMode,
                  onTap: () => onTap(item, globalIndex),
                  onLongPress: () => onLongPress(item),
                );
              },
              childCount: section.value.length,
            ),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              mainAxisSpacing: 2,
              crossAxisSpacing: 2,
            ),
          ),
        ],
        const SliverToBoxAdapter(child: SizedBox(height: 80)),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool hasFilters;

  const _EmptyState({required this.hasFilters});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            hasFilters ? Icons.filter_list_off : Icons.photo_library_outlined,
            size: 72,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 16),
          Text(
            hasFilters
                ? 'No hay fotos con estos filtros'
                : 'Aún no tienes fotos',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (!hasFilters)
            Text(
              'Usa el botón + para importar o tomar fotos',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                  ),
            ),
        ],
      ),
    );
  }
}

class _GalleryFab extends StatelessWidget {
  final VoidCallback onCamera;
  final VoidCallback onImport;

  const _GalleryFab({required this.onCamera, required this.onImport});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FloatingActionButton.small(
          heroTag: 'import',
          onPressed: onImport,
          tooltip: 'Importar fotos',
          child: const Icon(Icons.add_photo_alternate_outlined),
        ),
        const SizedBox(height: 8),
        FloatingActionButton(
          heroTag: 'camera',
          onPressed: onCamera,
          tooltip: 'Cámara',
          child: const Icon(Icons.camera_alt_outlined),
        ),
      ],
    );
  }
}

class _SortButton extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(galleryFilterProvider);

    return PopupMenuButton<MediaSortOrder>(
      icon: const Icon(Icons.sort),
      tooltip: 'Ordenar',
      initialValue: filter.sortOrder,
      onSelected: (order) =>
          ref.read(galleryFilterProvider.notifier).setSortOrder(order),
      itemBuilder: (_) => MediaSortOrder.values
          .map(
            (o) => PopupMenuItem(
              value: o,
              child: Row(
                children: [
                  if (filter.sortOrder == o)
                    const Icon(Icons.check, size: 16)
                  else
                    const SizedBox(width: 16),
                  const SizedBox(width: 8),
                  Text(o.label),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}
