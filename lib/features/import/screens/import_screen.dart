import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:photo_manager/photo_manager.dart';
import '../../../core/providers/repository_providers.dart';
import '../providers/import_provider.dart';

class ImportScreen extends ConsumerStatefulWidget {
  const ImportScreen({super.key});

  @override
  ConsumerState<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends ConsumerState<ImportScreen> {
  List<AssetEntity> _deviceAssets = [];
  final Set<String> _selectedIds = {};
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDeviceAssets();
  }

  Future<void> _loadDeviceAssets() async {
    final granted = await ref.read(permissionServiceProvider).requestMediaPermissions();
    if (!granted) {
      setState(() {
        _error = 'Permiso denegado. Actívalo en Ajustes.';
        _loading = false;
      });
      return;
    }

    final albums = await PhotoManager.getAssetPathList(
      type: RequestType.common,
    );

    final List<AssetEntity> assets = [];
    for (final album in albums) {
      final count = await album.assetCountAsync;
      assets.addAll(await album.getAssetListRange(start: 0, end: count));
    }

    // Deduplicate by id
    final seen = <String>{};
    final unique = assets.where((a) => seen.add(a.id)).toList();
    unique.sort((a, b) {
      final aTime = a.createDateTime;
      final bTime = b.createDateTime;
      return bTime.compareTo(aTime);
    });

    if (mounted) {
      setState(() {
        _deviceAssets = unique;
        _loading = false;
      });
    }
  }

  Future<void> _startImport() async {
    final selected = _deviceAssets.where((a) => _selectedIds.contains(a.id)).toList();
    if (selected.isEmpty) return;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => _ImportProgressDialog(assets: selected),
    );

    if (mounted) context.pop();
  }

  void _toggleSelect(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
  }

  void _selectAll() {
    setState(() {
      _selectedIds.addAll(_deviceAssets.map((a) => a.id));
    });
  }

  void _deselectAll() {
    setState(() => _selectedIds.clear());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Importar fotos'),
        actions: [
          if (!_loading)
            TextButton(
              onPressed: _selectedIds.length == _deviceAssets.length
                  ? _deselectAll
                  : _selectAll,
              child: Text(
                _selectedIds.length == _deviceAssets.length
                    ? 'Deselec. todo'
                    : 'Selec. todo',
              ),
            ),
        ],
      ),
      body: _buildBody(),
      bottomNavigationBar: _selectedIds.isNotEmpty
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton.icon(
                  onPressed: _startImport,
                  icon: const Icon(Icons.download),
                  label: Text(
                      'Importar ${_selectedIds.length} ${_selectedIds.length == 1 ? 'elemento' : 'elementos'}'),
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock_outline, size: 64),
            const SizedBox(height: 16),
            Text(_error!),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => ref.read(permissionServiceProvider).openSettings(),
              child: const Text('Abrir Ajustes'),
            ),
          ],
        ),
      );
    }
    if (_deviceAssets.isEmpty) {
      return const Center(child: Text('No se encontraron fotos o videos.'));
    }

    return GridView.builder(
      padding: const EdgeInsets.all(2),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 2,
        crossAxisSpacing: 2,
      ),
      itemCount: _deviceAssets.length,
      itemBuilder: (context, index) {
        final asset = _deviceAssets[index];
        final selected = _selectedIds.contains(asset.id);
        return GestureDetector(
          onTap: () => _toggleSelect(asset.id),
          child: _AssetThumbnail(asset: asset, selected: selected),
        );
      },
    );
  }
}

class _AssetThumbnail extends StatefulWidget {
  final AssetEntity asset;
  final bool selected;

  const _AssetThumbnail({required this.asset, required this.selected});

  @override
  State<_AssetThumbnail> createState() => _AssetThumbnailState();
}

class _AssetThumbnailState extends State<_AssetThumbnail> {
  Uint8List? _thumb;

  @override
  void initState() {
    super.initState();
    _loadThumb();
  }

  Future<void> _loadThumb() async {
    final data = await widget.asset.thumbnailDataWithSize(
      const ThumbnailSize(200, 200),
    );
    if (mounted) setState(() => _thumb = data);
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Stack(
      fit: StackFit.expand,
      children: [
        _thumb != null
            ? Image.memory(_thumb!, fit: BoxFit.cover)
            : Container(color: Colors.grey[800]),
        if (widget.asset.type == AssetType.video)
          const Positioned(
            bottom: 4,
            left: 4,
            child: Icon(Icons.videocam, color: Colors.white, size: 16),
          ),
        if (widget.selected)
          Container(
            color: color.withValues(alpha: 0.4),
            alignment: Alignment.topRight,
            padding: const EdgeInsets.all(4),
            child: CircleAvatar(
              radius: 10,
              backgroundColor: color,
              child: const Icon(Icons.check, size: 12, color: Colors.white),
            ),
          )
        else
          const Positioned(
            top: 4,
            right: 4,
            child: CircleAvatar(
              radius: 10,
              backgroundColor: Colors.black38,
            ),
          ),
      ],
    );
  }
}

class _ImportProgressDialog extends ConsumerWidget {
  final List<AssetEntity> assets;

  const _ImportProgressDialog({required this.assets});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(importProvider);

    // Start import on first build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (state is ImportIdle) {
        ref.read(importProvider.notifier).importAssets(assets);
      }
      if (state is ImportDone && context.mounted) {
        Navigator.of(context).pop();
        ref.read(importProvider.notifier).reset();
      }
    });

    return AlertDialog(
      title: const Text('Importando...'),
      content: state is ImportLoading
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LinearProgressIndicator(
                  value: state.total > 0 ? state.current / state.total : null,
                ),
                const SizedBox(height: 12),
                Text('${state.current} de ${state.total}'),
              ],
            )
          : const SizedBox(
              height: 40,
              child: Center(child: CircularProgressIndicator()),
            ),
    );
  }
}
