// lib/providers/local_database_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/local_database.dart';

// Le provider doit être ici, pas dans local_database.dart
final localDatabaseProvider = Provider<LocalDatabase>((ref) {
  return LocalDatabase();
});