import 'package:deep_manage_app/ApiService/SaleApi/SaleApi.dart';
import 'package:deep_manage_app/Model/Sale/SaleModel.dart';
import 'package:deep_manage_app/Service/ConnectivityService.dart';
import 'package:deep_manage_app/Service/OfflineDatabaseService.dart';
import 'package:flutter/foundation.dart';

/// Background engine that monitors network connectivity and syncs
/// queued offline sales & transactions to the server when online.
class OfflineSyncService {
  static bool _isSyncing = false;
  static SaleApi? _saleApi;

  static void initialize(SaleApi saleApi) {
    _saleApi = saleApi;

    // Listen to network changes
    ConnectivityService.onConnectivityChanged.listen((isOnline) {
      if (isOnline) {
        syncAllPendingData();
      }
    });

    // Check on startup
    syncAllPendingData();
  }

  /// Triggers a sync of all queued offline sales to the server
  static Future<void> syncAllPendingData() async {
    if (_isSyncing || _saleApi == null) return;

    final isOnline = await ConnectivityService.checkConnectivity();
    if (!isOnline) return;

    final pendingSales = await OfflineDatabaseService.getPendingSales();
    if (pendingSales.isEmpty) return;

    _isSyncing = true;
    int syncedCount = 0;

    if (kDebugMode) {
      print('[OfflineSyncService] Starting sync for ${pendingSales.length} items...');
    }

    for (var saleMap in List<Map<String, dynamic>>.from(pendingSales)) {
      try {
        final tempRef = saleMap['reference'] ?? saleMap['tempRef'] ?? '';
        final saleModel = SaleModel.fromJson(saleMap);
        final apiData = saleModel.toApiJson();

        await _saleApi!.addSale(apiData);
        await OfflineDatabaseService.removePendingSale(tempRef);
        syncedCount++;

        if (kDebugMode) {
          print('[OfflineSyncService] Synced sale: $tempRef');
        }
      } catch (e) {
        if (kDebugMode) {
          print('[OfflineSyncService] Sync error for sale item: $e');
        }
        // If it's a conflict or server error, continue or keep in queue
      }
    }

    _isSyncing = false;

    if (syncedCount > 0) {
      if (kDebugMode) {
        print('[OfflineSyncService] Completed sync: $syncedCount sales synced!');
      }
      // Daily summary at 11pm Bangladesh time will cover the overview.
    }
  }
}
