import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../ApiService/SaleApi/SaleApi.dart';
import '../Model/Offline/PendingSaleModel.dart';
import '../Utility/ErrorHandler.dart';
import 'ConnectivityService.dart';
import 'OfflineDatabaseService.dart';

/// Snapshot of the offline sales queue for the signed-in shop.
@immutable
class OfflineSyncStatus {
  final int pending;
  final int failed;
  final int review;
  final bool syncing;

  const OfflineSyncStatus({
    this.pending = 0,
    this.failed = 0,
    this.review = 0,
    this.syncing = false,
  });

  int get total => pending + failed + review;
  int get needsAttention => failed + review;
  bool get isEmpty => total == 0;

  @override
  bool operator ==(Object other) =>
      other is OfflineSyncStatus &&
      other.pending == pending &&
      other.failed == failed &&
      other.review == review &&
      other.syncing == syncing;

  @override
  int get hashCode => Object.hash(pending, failed, review, syncing);
}

enum _Outcome { synced, failed, review, retryLater, stop }

/// Sends sales saved offline to the server once the internet is back.
///
/// * Sends the stored `/sale/add` payload unchanged.
/// * Network trouble stops the run and keeps everything queued; the next
///   reconnect (or the retry timer) picks it up again.
/// * A sale the server refuses (4xx) is marked failed with the server's
///   message and is not retried on its own: the user retries or deletes it.
/// * Server errors (5xx) are retried with a growing delay.
/// * If an earlier attempt may have reached the server (reply timed out), the
///   sale is first looked up by reference so it is never saved twice; if that
///   cannot be checked, the user decides.
class OfflineSyncService {
  OfflineSyncService._();

  static SaleApi? _saleApi;
  static Dio? _dio;
  static bool _syncing = false;
  static Timer? _retryTimer;
  static int _retryStep = 0;
  static const List<int> _retryDelaysSeconds = [30, 60, 120, 300];

  /// Live queue counts for the banner and the Offline sales screen.
  static final ValueNotifier<OfflineSyncStatus> status =
      ValueNotifier(const OfflineSyncStatus());

  static final StreamController<int> _syncedController = StreamController<int>.broadcast();

  /// Emits how many sales a sync run delivered, so screens can refresh stock.
  static Stream<int> get onSalesSynced => _syncedController.stream;

  static Future<void> initialize(SaleApi saleApi, Dio dio) async {
    if (_saleApi != null) return; // MyApp.build can run more than once
    _saleApi = saleApi;
    _dio = dio;

    ConnectivityService.onConnectivityChanged.listen((isOnline) {
      if (isOnline) syncNow();
    });

    await OfflineDatabaseService.migrateLegacyData();
    await refreshStatus();
    unawaited(syncNow());
  }

  /// Re-reads the queue for the signed-in shop (e.g. after sign-in/out).
  static Future<void> refreshStatus() async {
    final queue = await OfflineDatabaseService.pendingSalesForCurrentShop();
    status.value = OfflineSyncStatus(
      pending: queue.where((s) => s.status == PendingSaleStatus.pending).length,
      failed: queue.where((s) => s.status == PendingSaleStatus.failed).length,
      review: queue.where((s) => s.status == PendingSaleStatus.review).length,
      syncing: _syncing,
    );
  }

  /// Sends every waiting sale for the signed-in shop, oldest first.
  static Future<void> syncNow() async {
    if (_syncing || _saleApi == null) return;
    final queue = await OfflineDatabaseService.pendingSalesForCurrentShop();
    final waiting = queue.where((s) => s.status == PendingSaleStatus.pending).toList();
    if (waiting.isEmpty) {
      await refreshStatus();
      return;
    }
    if (!await ConnectivityService.checkConnectivity()) {
      await refreshStatus();
      return;
    }

    _syncing = true;
    _retryTimer?.cancel();
    await refreshStatus();

    var synced = 0;
    var retryLater = false;
    try {
      for (final sale in waiting) {
        final outcome = await _syncOne(sale);
        if (outcome == _Outcome.synced) synced++;
        if (outcome == _Outcome.retryLater) retryLater = true;
        if (outcome == _Outcome.stop) break;
      }
    } finally {
      _syncing = false;
      await refreshStatus();
    }

    if (synced > 0) _syncedController.add(synced);
    if (retryLater) {
      _scheduleRetry();
    } else {
      _retryStep = 0;
    }
  }

  /// User asked to try a failed sale again.
  static Future<void> retry(PendingSaleModel sale) async {
    await OfflineDatabaseService.updatePendingSale(
      sale.copyWith(status: PendingSaleStatus.pending, clearError: true),
    );
    await refreshStatus();
    await syncNow();
  }

  /// User checked a "check needed" sale and wants it sent without the lookup.
  static Future<void> sendAnyway(PendingSaleModel sale) async {
    await OfflineDatabaseService.updatePendingSale(sale.copyWith(
      status: PendingSaleStatus.pending,
      checkServer: false,
      clearError: true,
    ));
    await refreshStatus();
    await syncNow();
  }

  /// User discarded a queued sale.
  static Future<void> delete(PendingSaleModel sale) async {
    await OfflineDatabaseService.removePendingSale(sale.localId);
    await refreshStatus();
  }

  // ─── One sale ──────────────────────────────────────────────────────────────

  static Future<_Outcome> _syncOne(PendingSaleModel sale) async {
    try {
      if (sale.checkServer) {
        final exists = await _existsOnServer(sale.reference);
        if (exists == true) {
          // Already saved by the attempt whose reply timed out.
          await OfflineDatabaseService.removePendingSale(sale.localId);
          return _Outcome.synced;
        }
        if (exists == null) {
          await OfflineDatabaseService.updatePendingSale(
            sale.copyWith(status: PendingSaleStatus.review, clearError: true),
          );
          return _Outcome.review;
        }
      }

      // Safety net: when the session ends mid-request the interceptor signs
      // the user out without completing the request, which would otherwise
      // leave this run waiting forever.
      await _saleApi!.addSale(sale.payload).timeout(const Duration(seconds: 90));
      await OfflineDatabaseService.removePendingSale(sale.localId);
      if (kDebugMode) debugPrint('[OfflineSync] synced ${sale.reference}');
      return _Outcome.synced;
    } on DioException catch (e) {
      final code = e.response?.statusCode;

      if (code == null) {
        // Never got an answer. If the request may have reached the server
        // (reply timed out), look it up before resending next time.
        final mayHaveArrived = e.type == DioExceptionType.receiveTimeout ||
            e.type == DioExceptionType.sendTimeout ||
            e.type == DioExceptionType.unknown;
        if (mayHaveArrived && !sale.checkServer) {
          await OfflineDatabaseService.updatePendingSale(sale.copyWith(checkServer: true));
        }
        return _Outcome.stop;
      }

      // Session problem: the interceptor already tried to renew it. Keep the
      // sale queued for when the user is signed in again.
      if (code == 401) return _Outcome.stop;

      if (code >= 400 && code < 500 && code != 408 && code != 429) {
        await OfflineDatabaseService.updatePendingSale(sale.copyWith(
          status: PendingSaleStatus.failed,
          attempts: sale.attempts + 1,
          lastError: ErrorHandler.parseErrorMessage(e),
        ));
        return _Outcome.failed;
      }

      await OfflineDatabaseService.updatePendingSale(sale.copyWith(attempts: sale.attempts + 1));
      return _Outcome.retryLater;
    } on TimeoutException {
      // No answer in time: it may have been saved, so look it up next time.
      await OfflineDatabaseService.updatePendingSale(sale.copyWith(checkServer: true));
      return _Outcome.stop;
    } catch (e) {
      // Not a network or server answer (e.g. a malformed old entry): it will
      // never succeed by retrying, so hand it to the user. The technical text
      // is for the log; the screen shows a plain explanation instead.
      if (kDebugMode) debugPrint('[OfflineSync] ${sale.reference} failed: $e');
      await OfflineDatabaseService.updatePendingSale(sale.copyWith(
        status: PendingSaleStatus.failed,
        attempts: sale.attempts + 1,
        clearError: true,
      ));
      return _Outcome.failed;
    }
  }

  /// Whether a sale with [reference] is already on the server: true / false,
  /// or null when it cannot be checked (no reference, or no permission to
  /// read sale reports). Network errors are rethrown to stop the run.
  static Future<bool?> _existsOnServer(String reference) async {
    if (reference.isEmpty || _dio == null) return null;
    try {
      final res = await _dio!
          .get('/sale-report', queryParameters: {'reference': reference})
          .timeout(const Duration(seconds: 60));
      final sales = res.data is Map ? res.data['sales'] : null;
      if (sales is! List) return null;
      final wanted = reference.toLowerCase();
      return sales.any((s) => s is Map && s['reference']?.toString().toLowerCase() == wanted);
    } on DioException catch (e) {
      if (e.response == null) rethrow;
      return null;
    }
  }

  static void _scheduleRetry() {
    final seconds = _retryDelaysSeconds[_retryStep.clamp(0, _retryDelaysSeconds.length - 1)];
    _retryStep++;
    _retryTimer?.cancel();
    _retryTimer = Timer(Duration(seconds: seconds), syncNow);
  }
}
