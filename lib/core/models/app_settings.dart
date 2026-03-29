import 'package:flutter/material.dart';

enum MediaSortOrder {
  capturedAtDesc,
  capturedAtAsc,
  importedAtDesc;

  String get label {
    switch (this) {
      case capturedAtDesc:
        return 'Más reciente primero';
      case capturedAtAsc:
        return 'Más antigua primero';
      case importedAtDesc:
        return 'Última importación';
    }
  }
}

class AppSettings {
  final ThemeMode themeMode;
  final int gridColumnCount;
  final MediaSortOrder sortOrder;
  final bool showVideoIndicator;
  final bool confirmOnDelete;

  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.gridColumnCount = 3,
    this.sortOrder = MediaSortOrder.capturedAtDesc,
    this.showVideoIndicator = true,
    this.confirmOnDelete = true,
  });

  AppSettings copyWith({
    ThemeMode? themeMode,
    int? gridColumnCount,
    MediaSortOrder? sortOrder,
    bool? showVideoIndicator,
    bool? confirmOnDelete,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      gridColumnCount: gridColumnCount ?? this.gridColumnCount,
      sortOrder: sortOrder ?? this.sortOrder,
      showVideoIndicator: showVideoIndicator ?? this.showVideoIndicator,
      confirmOnDelete: confirmOnDelete ?? this.confirmOnDelete,
    );
  }
}
