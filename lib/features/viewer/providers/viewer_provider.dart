import 'package:flutter_riverpod/flutter_riverpod.dart';

class ViewerState {
  final int currentIndex;
  final bool overlayVisible;

  const ViewerState({
    required this.currentIndex,
    this.overlayVisible = true,
  });

  ViewerState copyWith({int? currentIndex, bool? overlayVisible}) {
    return ViewerState(
      currentIndex: currentIndex ?? this.currentIndex,
      overlayVisible: overlayVisible ?? this.overlayVisible,
    );
  }
}

class ViewerNotifier extends StateNotifier<ViewerState> {
  ViewerNotifier(int initialIndex)
      : super(ViewerState(currentIndex: initialIndex));

  void goToIndex(int index) =>
      state = state.copyWith(currentIndex: index);

  void toggleOverlay() =>
      state = state.copyWith(overlayVisible: !state.overlayVisible);

  void showOverlay() => state = state.copyWith(overlayVisible: true);
  void hideOverlay() => state = state.copyWith(overlayVisible: false);
}

// Family provider — one per viewer session
final viewerProvider = StateNotifierProvider.family<ViewerNotifier, ViewerState, int>(
  (ref, initialIndex) => ViewerNotifier(initialIndex),
);
