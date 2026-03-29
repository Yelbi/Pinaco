import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/models/media_item.dart';
import '../../../core/models/media_type.dart';
import '../../../core/providers/repository_providers.dart';
import '../../../core/providers/settings_provider.dart';
import '../../../core/router/route_names.dart';
import '../../../core/router/app_router.dart';
import '../../gallery/widgets/media_grid_item.dart';

final _searchResultsProvider =
    FutureProvider.family<List<MediaItem>, _SearchQuery>((ref, q) async {
  if (q.query.isEmpty && q.type == null && q.dateFrom == null) return [];
  return ref.read(mediaRepositoryProvider).searchMedia(
        query: q.query.isEmpty ? null : q.query,
        type: q.type,
        dateFrom: q.dateFrom,
        dateTo: q.dateTo,
      );
});

class _SearchQuery {
  final String query;
  final MediaType? type;
  final DateTime? dateFrom;
  final DateTime? dateTo;

  const _SearchQuery({
    this.query = '',
    this.type,
    this.dateFrom,
    this.dateTo,
  });

  @override
  bool operator ==(Object other) =>
      other is _SearchQuery &&
      other.query == query &&
      other.type == type &&
      other.dateFrom == dateFrom &&
      other.dateTo == dateTo;

  @override
  int get hashCode => Object.hash(query, type, dateFrom, dateTo);
}

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _searchController = TextEditingController();
  MediaType? _selectedType;
  DateTime? _dateFrom;
  DateTime? _dateTo;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  _SearchQuery get _currentQuery => _SearchQuery(
        query: _query,
        type: _selectedType,
        dateFrom: _dateFrom,
        dateTo: _dateTo,
      );

  Future<void> _pickDateRange() async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      initialDateRange: _dateFrom != null && _dateTo != null
          ? DateTimeRange(start: _dateFrom!, end: _dateTo!)
          : null,
    );
    if (range != null) {
      setState(() {
        _dateFrom = range.start;
        _dateTo = range.end.add(const Duration(days: 1));
      });
    }
  }

  void _clearFilters() {
    setState(() {
      _selectedType = null;
      _dateFrom = null;
      _dateTo = null;
      _query = '';
      _searchController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final resultsAsync = ref.watch(_searchResultsProvider(_currentQuery));
    final columns = ref.watch(settingsProvider).gridColumnCount;

    return Scaffold(
      appBar: AppBar(title: const Text('Buscar')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Buscar por nombre...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(
              children: [
                _FilterChip(
                  label: 'Fotos',
                  selected: _selectedType == MediaType.photo,
                  onTap: () => setState(() {
                    _selectedType = _selectedType == MediaType.photo
                        ? null
                        : MediaType.photo;
                  }),
                  icon: Icons.image_outlined,
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Videos',
                  selected: _selectedType == MediaType.video,
                  onTap: () => setState(() {
                    _selectedType = _selectedType == MediaType.video
                        ? null
                        : MediaType.video;
                  }),
                  icon: Icons.videocam_outlined,
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: _dateFrom != null
                      ? '${_dateFrom!.day}/${_dateFrom!.month} - ${_dateTo!.day}/${_dateTo!.month}'
                      : 'Fecha',
                  selected: _dateFrom != null,
                  onTap: _pickDateRange,
                  icon: Icons.calendar_today_outlined,
                ),
                if (_selectedType != null || _dateFrom != null || _query.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  ActionChip(
                    label: const Text('Limpiar'),
                    avatar: const Icon(Icons.close, size: 16),
                    onPressed: _clearFilters,
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: resultsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (items) {
                if (_currentQuery.query.isEmpty &&
                    _currentQuery.type == null &&
                    _currentQuery.dateFrom == null) {
                  return const _SearchHint();
                }
                if (items.isEmpty) {
                  return const Center(child: Text('Sin resultados'));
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
                    onTap: () => context.pushNamed(
                      RouteNames.viewer,
                      extra: ViewerArgs(
                        mediaIds: items.map((m) => m.id).toList(),
                        initialIndex: index,
                      ),
                    ),
                    onLongPress: () {},
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData icon;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      avatar: Icon(icon, size: 16),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}

class _SearchHint extends StatelessWidget {
  const _SearchHint();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search, size: 64,
              color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 16),
          Text('Busca por nombre, fecha o tipo',
              style: TextStyle(
                  color: Theme.of(context).colorScheme.outline)),
        ],
      ),
    );
  }
}
