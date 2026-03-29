import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/album.dart';
import '../../../core/providers/repository_providers.dart';

final albumsProvider = StreamProvider<List<Album>>((ref) {
  return ref.watch(albumRepositoryProvider).watchAllAlbums();
});

final albumByIdProvider =
    FutureProvider.family<Album?, String>((ref, albumId) {
  return ref.read(albumRepositoryProvider).getById(albumId);
});
