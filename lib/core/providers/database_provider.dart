import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/app_database.dart';

// Overridden in main.dart with the actual AppDatabase instance.
final appDatabaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError('Override in ProviderScope'),
);
