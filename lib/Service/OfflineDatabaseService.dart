import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../Model/Offline/PendingSaleModel.dart';
import 'ConnectivityService.dart';

/// On-device storage for offline mode: cached lists for selling without
/// internet, and the queue of sales waiting to reach the server.
///
/// * Data lives in private JSON files (not SharedPreferences, which Android
///   loads into memory at every launch). Writes go to a temp file that is then
///   renamed over the old one, so a crash mid-write never corrupts the file.
/// * Every change to a file runs one at a time, so a sync removing a sale and
///   a new sale being queued can never overwrite each other.
/// * Caches are kept per shop (tenant). The sales queue is shared, but every
///   sale records its shop and only syncs while that shop is signed in.
class OfflineDatabaseService {
  // Cached lists (per shop).
  static const String products = 'products';
  static const String outlets = 'outlets';
  static const String users = 'users';
  static const String paymentTypes = 'payment_types';
  static const String taxRates = 'tax_rates';
  static const String shopSettings = 'shop_settings';
  static const String _outletStock = 'outlet_stock';

  static const String _queueFile = 'sales_queue';

  // Pre-file-storage keys, migrated once by [migrateLegacyData].
  static const String _legacyProductsKey = 'offline_cached_products';
  static const String _legacySalesKey = 'offline_pending_sales';

  static Directory? _dir;
  static final Map<String, Future<void>> _locks = {};
  static final Map<String, Object?> _memory = {};

  // ─── Shop scope ────────────────────────────────────────────────────────────

  /// The signed-in shop, or '' when nobody is signed in.
  static Future<String> currentScope() async {
    final prefs = await SharedPreferences.getInstance();
    final tenant = prefs.getString('tenantId');
    if (tenant != null && tenant.isNotEmpty) return tenant;
    return prefs.getString('userId') ?? '';
  }

  // ─── Cached lists ──────────────────────────────────────────────────────────

  /// Whether a failed load should fall back to the cached copy: the server
  /// gave no answer (offline, timeout) or is down (5xx). A real refusal such
  /// as 403 is shown to the user instead of being hidden behind old data.
  static bool canServeFromCache(Object error) {
    if (error is DioException) {
      final code = error.response?.statusCode;
      if (code != null) return code >= 500;
    }
    return ConnectivityService.isConnectionError(error);
  }

  /// Replaces the cached copy of [name] for the signed-in shop.
  static Future<void> cacheList(String name, List<Map<String, dynamic>> items) async {
    final scope = await currentScope();
    if (scope.isEmpty) return;
    await _write(_scoped(scope, name), items);
  }

  /// The cached copy of [name] for the signed-in shop (empty if none).
  static Future<List<Map<String, dynamic>>> getCachedList(String name) async {
    final scope = await currentScope();
    if (scope.isEmpty) return [];
    final data = await _read(_scoped(scope, name));
    return _asMapList(data);
  }

  static Future<void> cacheObject(String name, Map<String, dynamic> value) async {
    final scope = await currentScope();
    if (scope.isEmpty) return;
    await _write(_scoped(scope, name), value);
  }

  static Future<Map<String, dynamic>?> getCachedObject(String name) async {
    final scope = await currentScope();
    if (scope.isEmpty) return null;
    final data = await _read(_scoped(scope, name));
    return data is Map ? data.cast<String, dynamic>() : null;
  }

  static Future<void> cacheProducts(List<Map<String, dynamic>> items) =>
      cacheList(products, items);

  static Future<List<Map<String, dynamic>>> getCachedProducts() =>
      getCachedList(products);

  /// Saves the POS stock per product for one outlet.
  static Future<void> cacheOutletStock(String outletId, Map<String, double> stock) async {
    final scope = await currentScope();
    if (scope.isEmpty) return;
    final file = _scoped(scope, _outletStock);
    await _locked(file, () async {
      final all = (await _readUnlocked(file) as Map?)?.cast<String, dynamic>() ?? {};
      all[outletId] = stock;
      await _writeUnlocked(file, all);
    });
  }

  /// The saved POS stock for [outletId], or null if it was never saved.
  static Future<Map<String, double>?> getCachedOutletStock(String outletId) async {
    final scope = await currentScope();
    if (scope.isEmpty) return null;
    final all = await _read(_scoped(scope, _outletStock));
    final entry = all is Map ? all[outletId] : null;
    if (entry is! Map) return null;
    return entry.map((k, v) => MapEntry(k.toString(), (v as num?)?.toDouble() ?? 0));
  }

  /// Takes an offline sale's quantities off the cached stock (product list
  /// and that outlet's POS stock), so the next sale sees what is left.
  static Future<void> applySaleToCachedStock(String? outletId, List<Map<String, dynamic>> items) async {
    final scope = await currentScope();
    if (scope.isEmpty || items.isEmpty) return;

    final sold = <String, double>{};
    for (final i in items) {
      final id = (i['productId'] ?? (i['product'] is Map ? i['product']['id'] : null))?.toString();
      final qty = (i['quantity'] as num?)?.toDouble() ?? 0;
      if (id != null && id.isNotEmpty && qty > 0) sold[id] = (sold[id] ?? 0) + qty;
    }
    if (sold.isEmpty) return;

    final productFile = _scoped(scope, products);
    await _locked(productFile, () async {
      final list = _asMapList(await _readUnlocked(productFile));
      if (list.isEmpty) return;
      for (final p in list) {
        final qty = sold[p['id']?.toString()];
        if (qty == null) continue;
        final current = (p['stock'] as num?)?.toDouble() ?? 0;
        p['stock'] = max(0.0, current - qty);
      }
      await _writeUnlocked(productFile, list);
    });

    if (outletId == null || outletId.isEmpty) return;
    final stockFile = _scoped(scope, _outletStock);
    await _locked(stockFile, () async {
      final all = (await _readUnlocked(stockFile) as Map?)?.cast<String, dynamic>();
      final entry = all?[outletId];
      if (all == null || entry is! Map) return;
      final updated = entry.map((k, v) {
        final qty = sold[k.toString()];
        final current = (v as num?)?.toDouble() ?? 0;
        return MapEntry(k.toString(), qty == null ? current : max(0.0, current - qty));
      });
      all[outletId] = updated;
      await _writeUnlocked(stockFile, all);
    });
  }

  // ─── Sales queue ───────────────────────────────────────────────────────────

  /// Saves a sale to send later. [payload] must be `SaleModel.toApiJson()`.
  static Future<PendingSaleModel> queueSale(
    Map<String, dynamic> payload, {
    bool checkServer = false,
    Map<String, dynamic> meta = const {},
  }) async {
    final sale = PendingSaleModel(
      localId: _newLocalId(),
      ownerKey: await currentScope(),
      createdAt: DateTime.now(),
      // Round-trip through JSON so what is stored is exactly what is sent.
      payload: (jsonDecode(jsonEncode(payload)) as Map).cast<String, dynamic>(),
      checkServer: checkServer,
      meta: meta,
    );
    await _mutateQueue((q) => q..add(sale));
    return sale;
  }

  /// Queued sales for the signed-in shop, oldest first. Sales saved before a
  /// shop was recorded (older app versions) are claimed by the current shop.
  static Future<List<PendingSaleModel>> pendingSalesForCurrentShop() async {
    final scope = await currentScope();
    if (scope.isEmpty) return [];
    var claimed = false;
    final result = <PendingSaleModel>[];
    await _mutateQueue((q) {
      for (var i = 0; i < q.length; i++) {
        if (q[i].ownerKey.isEmpty) {
          q[i] = q[i].copyWith(ownerKey: scope);
          claimed = true;
        }
      }
      result.addAll(q.where((s) => s.ownerKey == scope));
      return q;
    }, save: () => claimed);
    result.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return result;
  }

  static Future<void> updatePendingSale(PendingSaleModel sale) => _mutateQueue((q) {
        final i = q.indexWhere((s) => s.localId == sale.localId);
        if (i >= 0) q[i] = sale;
        return q;
      });

  static Future<void> removePendingSale(String localId) =>
      _mutateQueue((q) => q..removeWhere((s) => s.localId == localId));

  // ─── Migration ─────────────────────────────────────────────────────────────

  /// Moves data written by older versions (SharedPreferences) into files.
  /// Old queued sales are kept; the old key is deleted only after the new file
  /// is safely written.
  static Future<void> migrateLegacyData() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final legacySales = prefs.getString(_legacySalesKey);
      if (legacySales != null && legacySales.isNotEmpty) {
        final decoded = jsonDecode(legacySales);
        final list = decoded is List ? decoded.whereType<Map>().toList() : const <Map>[];
        if (list.isNotEmpty) {
          final scope = await currentScope();
          await _mutateQueue((q) {
            for (final raw in list) {
              final payload = raw.cast<String, dynamic>();
              q.add(PendingSaleModel(
                localId: _newLocalId(),
                ownerKey: scope, // '' = claimed by the next shop to sign in
                createdAt: DateTime.now(),
                payload: payload,
              ));
            }
            return q;
          });
        }
        await prefs.remove(_legacySalesKey);
      }

      final legacyProducts = prefs.getString(_legacyProductsKey);
      if (legacyProducts != null) {
        final scope = await currentScope();
        if (scope.isNotEmpty && (await getCachedProducts()).isEmpty) {
          final decoded = jsonDecode(legacyProducts);
          if (decoded is List) await cacheProducts(_asMapList(decoded));
        }
        await prefs.remove(_legacyProductsKey);
      }
    } catch (e) {
      if (kDebugMode) debugPrint('[OfflineDatabaseService] migration error: $e');
    }
  }

  // ─── Internals ─────────────────────────────────────────────────────────────

  static Future<void> _mutateQueue(
    List<PendingSaleModel> Function(List<PendingSaleModel> queue) change, {
    bool Function()? save,
  }) {
    return _locked(_queueFile, () async {
      final raw = await _readUnlocked(_queueFile);
      final queue = raw is List
          ? raw.whereType<Map>().map((m) => PendingSaleModel.fromJson(m.cast<String, dynamic>())).toList()
          : <PendingSaleModel>[];
      final updated = change(queue);
      if (save == null || save()) {
        await _writeUnlocked(_queueFile, updated.map((s) => s.toJson()).toList());
      }
    });
  }

  static String _scoped(String scope, String name) =>
      '${scope.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_')}/$name';

  static String _newLocalId() =>
      '${DateTime.now().microsecondsSinceEpoch}-${Random.secure().nextInt(1 << 32)}';

  static List<Map<String, dynamic>> _asMapList(Object? data) => data is List
      ? data.whereType<Map>().map((m) => m.cast<String, dynamic>()).toList()
      : <Map<String, dynamic>>[];

  /// Points storage at [dir] and forgets everything held in memory.
  @visibleForTesting
  static void useDirectoryForTesting(Directory dir) {
    _dir = dir;
    _memory.clear();
    _locks.clear();
  }

  static Future<Directory> _root() async {
    if (_dir != null) return _dir!;
    final base = await getApplicationSupportDirectory();
    final dir = Directory('${base.path}${Platform.pathSeparator}offline');
    if (!await dir.exists()) await dir.create(recursive: true);
    return _dir = dir;
  }

  static Future<File> _file(String name) async {
    final root = await _root();
    final file = File('${root.path}/$name.json');
    await file.parent.create(recursive: true);
    return file;
  }

  /// Runs [action] after any earlier action on the same file has finished.
  static Future<T> _locked<T>(String name, Future<T> Function() action) {
    final previous = _locks[name] ?? Future<void>.value();
    final done = Completer<void>();
    _locks[name] = done.future;
    return previous.then((_) => action()).whenComplete(done.complete);
  }

  static Future<Object?> _read(String name) => _locked(name, () => _readUnlocked(name));

  static Future<void> _write(String name, Object value) =>
      _locked(name, () => _writeUnlocked(name, value));

  static Future<Object?> _readUnlocked(String name) async {
    if (_memory.containsKey(name)) return _copy(_memory[name]);
    try {
      final file = await _file(name);
      if (!await file.exists()) return null;
      final text = await file.readAsString();
      final data = text.isEmpty ? null : jsonDecode(text);
      _memory[name] = data;
      return _copy(data);
    } catch (e) {
      if (kDebugMode) debugPrint('[OfflineDatabaseService] read $name failed: $e');
      return null;
    }
  }

  static Future<void> _writeUnlocked(String name, Object value) async {
    final file = await _file(name);
    final temp = File('${file.path}.tmp');
    final text = jsonEncode(value);
    await temp.writeAsString(text, flush: true);
    try {
      await temp.rename(file.path);
    } on FileSystemException {
      // Windows cannot rename over an existing file.
      if (await file.exists()) await file.delete();
      await temp.rename(file.path);
    }
    _memory[name] = jsonDecode(text);
  }

  /// Callers get their own copy, so editing it never changes the cache.
  static Object? _copy(Object? data) => data == null ? null : jsonDecode(jsonEncode(data));
}
