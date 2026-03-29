import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'route_names.dart';
import '../../features/gallery/screens/gallery_screen.dart';
import '../../features/albums/screens/albums_screen.dart';
import '../../features/albums/screens/album_detail_screen.dart';
import '../../features/search/screens/search_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../../features/viewer/screens/viewer_screen.dart';
import '../../features/camera/screens/camera_screen.dart';
import '../../features/import/screens/import_screen.dart';
import '../../features/editor/screens/image_editor_screen.dart';
import '../../features/editor/screens/video_trim_screen.dart';
import '../models/media_item.dart';
import '../widgets/main_shell.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: RoutePaths.gallery,
    routes: [
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: RoutePaths.gallery,
            name: RouteNames.gallery,
            builder: (_, __) => const GalleryScreen(),
          ),
          GoRoute(
            path: RoutePaths.albums,
            name: RouteNames.albums,
            builder: (_, __) => const AlbumsScreen(),
            routes: [
              GoRoute(
                path: ':albumId',
                name: RouteNames.albumDetail,
                builder: (_, state) => AlbumDetailScreen(
                  albumId: state.pathParameters['albumId']!,
                ),
              ),
            ],
          ),
          GoRoute(
            path: RoutePaths.search,
            name: RouteNames.search,
            builder: (_, __) => const SearchScreen(),
          ),
          GoRoute(
            path: RoutePaths.settings,
            name: RouteNames.settings,
            builder: (_, __) => const SettingsScreen(),
          ),
        ],
      ),
      GoRoute(
        path: RoutePaths.viewer,
        name: RouteNames.viewer,
        builder: (_, state) {
          final extra = state.extra as ViewerArgs;
          return ViewerScreen(
            mediaIds: extra.mediaIds,
            initialIndex: extra.initialIndex,
          );
        },
      ),
      GoRoute(
        path: RoutePaths.camera,
        name: RouteNames.camera,
        builder: (_, __) => const CameraScreen(),
      ),
      GoRoute(
        path: RoutePaths.importMedia,
        name: RouteNames.importMedia,
        builder: (_, __) => const ImportScreen(),
      ),
      GoRoute(
        path: RoutePaths.imageEditor,
        name: RouteNames.imageEditor,
        builder: (_, state) {
          final item = state.extra as MediaItem;
          return ImageEditorScreen(mediaItem: item);
        },
      ),
      GoRoute(
        path: RoutePaths.videoTrim,
        name: RouteNames.videoTrim,
        builder: (_, state) {
          final item = state.extra as MediaItem;
          return VideoTrimScreen(mediaItem: item);
        },
      ),
    ],
  );
});

class ViewerArgs {
  final List<String> mediaIds;
  final int initialIndex;

  const ViewerArgs({
    required this.mediaIds,
    required this.initialIndex,
  });
}
