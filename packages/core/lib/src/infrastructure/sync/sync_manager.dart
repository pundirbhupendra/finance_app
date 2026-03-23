import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';

import 'package:core/src/utils/logger.dart';
import 'package:core/src/infrastructure/networking/network_info.dart';
import 'package:core/src/infrastructure/storage/database.dart';
import 'package:core/src/infrastructure/sync/sync_handler.dart';

/// Sync manager to handle offline-first synchronization
@lazySingleton
class SyncManager {
  SyncManager(
    this._database,
    this._networkInfo,
  ) {
    _init();
  }

  final AppDatabase _database;
  final NetworkInfo _networkInfo;

  final Map<String, SyncHandler> _handlers = {};
  StreamSubscription<bool>? _connectivitySubscription;
  bool _isSyncing = false;

  void _init() {
    // Listen to connectivity changes and trigger sync
    _connectivitySubscription = _networkInfo.onConnectivityChanged.listen(
      (isConnected) {
        if (isConnected && !_isSyncing) {
          syncAll();
        }
      },
    );
  }

  /// Register a sync handler for a specific entity type
  void registerHandler(SyncHandler handler) {
    _handlers[handler.entityType] = handler;
    AppLogger.d('Registered sync handler for: ${handler.entityType}');
  }

  /// Add an operation to the sync queue
  Future<void> addToSyncQueue({
    required String entityType,
    required String entityId,
    required String operation,
    required Map<String, dynamic> data,
  }) async {
    await _database.into(_database.syncQueue).insert(
          SyncQueueCompanion.insert(
            entityType: entityType,
            entityId: entityId,
            operation: operation,
            data: jsonEncode(data),
          ),
        );

    // Try to sync immediately if connected
    final isConnected = await _networkInfo.isConnected;
    if (isConnected && !_isSyncing) {
      unawaited(syncAll());
    }
  }

  /// Sync all pending operations
  Future<void> syncAll() async {
    if (_isSyncing) {
      AppLogger.d('Sync already in progress, skipping...');
      return;
    }

    _isSyncing = true;
    AppLogger.i('Starting sync...');

    try {
      final pendingItems = await _database.select(_database.syncQueue).get();

      if (pendingItems.isEmpty) {
        AppLogger.d('No pending items to sync');
        return;
      }

      for (final item in pendingItems) {
        try {
          // HEALING STEP: If the data OR entityId contains the invalid placeholder, just drop it.
          // It's already corrupted and will never pass Supabase UUID validation.
          if (item.data.contains('current-user-id') ||
              item.entityId == 'current-user-id') {
            AppLogger.w('💥 PERMANENTLY REMOVING CORRUPTED SYNC ITEM:');
            AppLogger.d('   - Item ID: ${item.id}');
            AppLogger.d('   - Entity: ${item.entityType} (${item.entityId})');
            AppLogger.d(
                '   - Reason: Contains invalid UUID placeholder "current-user-id"');

            await _database.delete(_database.syncQueue).delete(item);
            continue;
          }

          await _syncItem(item);

          // Remove from queue on success
          await _database.delete(_database.syncQueue).delete(item);

          AppLogger.d('Synced ${item.entityType} ${item.entityId}');
        } catch (e, stackTrace) {
          AppLogger.e(
            'Failed to sync ${item.entityType} ${item.entityId}',
            error: e,
            stackTrace: stackTrace,
          );

          // Increment retry count
          await (_database.update(_database.syncQueue)
                ..where((tbl) => tbl.id.equals(item.id)))
              .write(
            SyncQueueCompanion(
              retryCount: Value(item.retryCount + 1),
            ),
          );

          // Remove from queue if retry count exceeds limit
          if (item.retryCount >= 5) {
            AppLogger.w(
              'Max retries exceeded for ${item.entityType} ${item.entityId}, '
              'removing from queue',
            );
            await _database.delete(_database.syncQueue).delete(item);
          }
        }
      }

      AppLogger.i('Sync completed');
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> _syncItem(SyncQueueData item) async {
    final handler = _handlers[item.entityType];
    if (handler == null) {
      AppLogger.w(
          'No sync handler registered for entity type: ${item.entityType}');
      return;
    }

    final Map<String, dynamic> data =
        jsonDecode(item.data) as Map<String, dynamic>;

    await handler.syncItem(
      id: item.entityId,
      operation: item.operation,
      data: data,
    );
  }

  /// Dispose resources
  void dispose() {
    _connectivitySubscription?.cancel();
  }
}
