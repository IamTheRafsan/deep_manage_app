import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Service managing offline product caching, local stock deductions,
/// and the offline pending sales queue.
class OfflineDatabaseService {
  static const String _keyProducts = 'offline_cached_products';
  static const String _keyPendingSales = 'offline_pending_sales';
  static const String _keyPendingPurchases = 'offline_pending_purchases';

  // ─── Products Cache ────────────────────────────────────────────────────────

  /// Save fetched products list to local cache
  static Future<void> cacheProducts(List<Map<String, dynamic>> productsJson) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyProducts, jsonEncode(productsJson));
    } catch (e) {
      if (kDebugMode) print('[OfflineDatabaseService] cacheProducts error: $e');
    }
  }

  /// Get cached products list
  static Future<List<Map<String, dynamic>>> getCachedProducts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final str = prefs.getString(_keyProducts);
      if (str == null || str.isEmpty) return [];
      final List list = jsonDecode(str);
      return list.cast<Map<String, dynamic>>();
    } catch (e) {
      if (kDebugMode) print('[OfflineDatabaseService] getCachedProducts error: $e');
      return [];
    }
  }

  /// Deduct stock of a product locally when an offline sale occurs
  static Future<void> deductLocalProductStock(String productId, double qty) async {
    try {
      final products = await getCachedProducts();
      for (var p in products) {
        if (p['productId']?.toString() == productId || p['id']?.toString() == productId) {
          final currentStock = (p['stock'] ?? p['quantity'] ?? 0.0) as num;
          p['stock'] = (currentStock - qty).clamp(0, double.infinity);
        }
      }
      await cacheProducts(products);
    } catch (e) {
      if (kDebugMode) print('[OfflineDatabaseService] deductLocalStock error: $e');
    }
  }

  // ─── Pending Sales Queue ────────────────────────────────────────────────────

  /// Add a sale invoice to the offline sync queue
  static Future<void> queueOfflineSale(Map<String, dynamic> saleData) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final currentQueue = await getPendingSales();
      currentQueue.add(saleData);
      await prefs.setString(_keyPendingSales, jsonEncode(currentQueue));
    } catch (e) {
      if (kDebugMode) print('[OfflineDatabaseService] queueOfflineSale error: $e');
    }
  }

  /// Retrieve all sales waiting to be synced
  static Future<List<Map<String, dynamic>>> getPendingSales() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final str = prefs.getString(_keyPendingSales);
      if (str == null || str.isEmpty) return [];
      final List list = jsonDecode(str);
      return list.cast<Map<String, dynamic>>();
    } catch (e) {
      if (kDebugMode) print('[OfflineDatabaseService] getPendingSales error: $e');
      return [];
    }
  }

  /// Remove a sale from the queue after it has been successfully synced
  static Future<void> removePendingSale(String tempRef) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final queue = await getPendingSales();
      queue.removeWhere((item) => item['reference'] == tempRef || item['tempRef'] == tempRef);
      await prefs.setString(_keyPendingSales, jsonEncode(queue));
    } catch (e) {
      if (kDebugMode) print('[OfflineDatabaseService] removePendingSale error: $e');
    }
  }

  /// Clear all pending sales (e.g. after complete batch sync)
  static Future<void> clearPendingSales() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyPendingSales);
  }
}
