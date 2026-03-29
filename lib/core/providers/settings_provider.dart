import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_settings.dart';

class SettingsNotifier extends StateNotifier<AppSettings> {
  SettingsNotifier() : super(const AppSettings()) {
    _load();
  }

  static const _keyThemeMode = 'themeMode';
  static const _keyGridColumns = 'gridColumns';
  static const _keySortOrder = 'sortOrder';
  static const _keyShowVideoIndicator = 'showVideoIndicator';
  static const _keyConfirmOnDelete = 'confirmOnDelete';

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final themeModeIndex = prefs.getInt(_keyThemeMode) ?? 0;
    final gridColumns = prefs.getInt(_keyGridColumns) ?? 3;
    final sortOrderIndex = prefs.getInt(_keySortOrder) ?? 0;
    final showVideoIndicator = prefs.getBool(_keyShowVideoIndicator) ?? true;
    final confirmOnDelete = prefs.getBool(_keyConfirmOnDelete) ?? true;

    state = AppSettings(
      themeMode: ThemeMode.values[themeModeIndex.clamp(0, 2)],
      gridColumnCount: gridColumns.clamp(2, 4),
      sortOrder: MediaSortOrder.values[sortOrderIndex.clamp(0, 2)],
      showVideoIndicator: showVideoIndicator,
      confirmOnDelete: confirmOnDelete,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyThemeMode, mode.index);
  }

  Future<void> setGridColumnCount(int count) async {
    state = state.copyWith(gridColumnCount: count.clamp(2, 4));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyGridColumns, count);
  }

  Future<void> setSortOrder(MediaSortOrder order) async {
    state = state.copyWith(sortOrder: order);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keySortOrder, order.index);
  }

  Future<void> setShowVideoIndicator(bool value) async {
    state = state.copyWith(showVideoIndicator: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyShowVideoIndicator, value);
  }

  Future<void> setConfirmOnDelete(bool value) async {
    state = state.copyWith(confirmOnDelete: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyConfirmOnDelete, value);
  }
}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, AppSettings>(
  (ref) => SettingsNotifier(),
);
