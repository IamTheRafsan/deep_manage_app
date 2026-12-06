import 'dart:convert';
import 'dart:io';

import 'package:deep_manage_app/Model/Offline/PendingSaleModel.dart';
import 'package:deep_manage_app/Model/Sale/SaleModel.dart';
import 'package:deep_manage_app/Service/OfflineDatabaseService.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory dir;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'tenantId': 'shop-a'});
    dir = await Directory.systemTemp.createTemp('offline_test');
    OfflineDatabaseService.useDirectoryForTesting(dir);
  });

  tearDown(() async {
    if (await dir.exists()) await dir.delete(recursive: true);
  });

  Future<void> signInAs(String tenantId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('tenantId', tenantId);
  }

  group('cached lists', () {
    test('store and read back products', () async {
      await OfflineDatabaseService.cacheProducts([
        {'id': '1', 'name': 'Miniket Rice', 'stock': 10.0, 'price': 70.0},
        {'id': '2', 'name': 'Soyabean Oil', 'stock': 5.0, 'price': 190.0},
      ]);

      final products = await OfflineDatabaseService.getCachedProducts();
      expect(products.length, 2);
      expect(products.first['name'], 'Miniket Rice');
    });

    test('are kept per shop', () async {
      await OfflineDatabaseService.cacheProducts([
        {'id': '1', 'name': 'Shop A item'},
      ]);
      await signInAs('shop-b');
      expect(await OfflineDatabaseService.getCachedProducts(), isEmpty);

      await signInAs('shop-a');
      expect((await OfflineDatabaseService.getCachedProducts()).single['name'], 'Shop A item');
    });

    test('survive a restart (read from disk, not memory)', () async {
      await OfflineDatabaseService.cacheList(OfflineDatabaseService.outlets, [
        {'id': '7', 'name': 'Main branch'},
      ]);
      OfflineDatabaseService.useDirectoryForTesting(dir);

      final outlets = await OfflineDatabaseService.getCachedList(OfflineDatabaseService.outlets);
      expect(outlets.single['name'], 'Main branch');
    });
  });

  test('an offline sale comes off the cached product and outlet stock', () async {
    await OfflineDatabaseService.cacheProducts([
      {'id': 'p1', 'name': 'Sugar', 'stock': 15.0},
    ]);
    await OfflineDatabaseService.cacheOutletStock('3', {'p1': 6.0});

    await OfflineDatabaseService.applySaleToCachedStock('3', [
      {'productId': 'p1', 'quantity': 4.0},
    ]);

    expect((await OfflineDatabaseService.getCachedProducts()).single['stock'], 11.0);
    expect((await OfflineDatabaseService.getCachedOutletStock('3'))!['p1'], 2.0);
  });

  group('sales queue', () {
    test('stores the exact API payload, which builds without errors', () async {
      final sale = SaleModel(
        id: '',
        reference: 'POS-1',
        outletId: '3',
        paymentTypeId: '2',
        totalAmount: 140,
        paidAmount: 140,
        paymentStatus: 'PAID',
        saleItems: [
          {'productId': '11', 'quantity': 2.0, 'salePrice': 70.0},
        ],
      );
      final payload = sale.toApiJson();

      await OfflineDatabaseService.queueSale(payload, meta: {'total': 140.0});
      final queued = (await OfflineDatabaseService.pendingSalesForCurrentShop()).single;

      expect(jsonEncode(queued.payload), jsonEncode(payload));
      expect(queued.reference, 'POS-1');
      expect(queued.status, PendingSaleStatus.pending);
      expect(queued.itemCount, 1);
      expect(queued.total, 140.0);
    });

    test('removes by local id, never by reference', () async {
      // Two sales with the same (blank) reference: removing one keeps the other.
      final a = await OfflineDatabaseService.queueSale({'reference': ''});
      await OfflineDatabaseService.queueSale({'reference': ''});

      await OfflineDatabaseService.removePendingSale(a.localId);

      final left = await OfflineDatabaseService.pendingSalesForCurrentShop();
      expect(left.length, 1);
      expect(left.single.localId, isNot(a.localId));
    });

    test('only shows a shop its own sales', () async {
      await OfflineDatabaseService.queueSale({'reference': 'A-1'});
      await signInAs('shop-b');
      await OfflineDatabaseService.queueSale({'reference': 'B-1'});

      final forB = await OfflineDatabaseService.pendingSalesForCurrentShop();
      expect(forB.map((s) => s.reference), ['B-1']);

      await signInAs('shop-a');
      final forA = await OfflineDatabaseService.pendingSalesForCurrentShop();
      expect(forA.map((s) => s.reference), ['A-1']);
    });

    test('keeps status changes', () async {
      final sale = await OfflineDatabaseService.queueSale({'reference': 'R-1'});
      await OfflineDatabaseService.updatePendingSale(
        sale.copyWith(status: PendingSaleStatus.failed, lastError: 'Not enough stock'),
      );

      final stored = (await OfflineDatabaseService.pendingSalesForCurrentShop()).single;
      expect(stored.status, PendingSaleStatus.failed);
      expect(stored.lastError, 'Not enough stock');
    });
  });

  test('moves sales and products saved by the old version', () async {
    SharedPreferences.setMockInitialValues({
      'tenantId': 'shop-a',
      'offline_pending_sales': jsonEncode([
        {'reference': 'OLD-1', 'outlet': 3, 'saleItem': []},
      ]),
      'offline_cached_products': jsonEncode([
        {'id': '1', 'name': 'Old cache'},
      ]),
    });

    await OfflineDatabaseService.migrateLegacyData();

    final queue = await OfflineDatabaseService.pendingSalesForCurrentShop();
    expect(queue.single.reference, 'OLD-1');
    expect((await OfflineDatabaseService.getCachedProducts()).single['name'], 'Old cache');

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('offline_pending_sales'), isNull);
    expect(prefs.getString('offline_cached_products'), isNull);
  });

  test('falls back to the cache only when the server gave no answer or is down', () {
    final options = RequestOptions(path: '/x');
    DioException withStatus(int code) => DioException(
          requestOptions: options,
          response: Response(requestOptions: options, statusCode: code),
          type: DioExceptionType.badResponse,
        );

    expect(
      OfflineDatabaseService.canServeFromCache(
          DioException(requestOptions: options, type: DioExceptionType.connectionError)),
      isTrue,
    );
    expect(OfflineDatabaseService.canServeFromCache(withStatus(503)), isTrue);
    expect(OfflineDatabaseService.canServeFromCache(withStatus(403)), isFalse);
  });
}
