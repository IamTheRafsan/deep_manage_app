import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:deep_manage_app/Service/OfflineDatabaseService.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  group('OfflineDatabaseService Tests', () {
    test('cacheProducts and getCachedProducts should store and retrieve products', () async {
      final sampleProducts = [
        {'id': '1', 'name': 'Miniket Rice', 'stock': 10.0, 'price': 70.0},
        {'id': '2', 'name': 'Soyabean Oil', 'stock': 5.0, 'price': 190.0},
      ];

      await OfflineDatabaseService.cacheProducts(sampleProducts);
      final retrieved = await OfflineDatabaseService.getCachedProducts();

      expect(retrieved.length, equals(2));
      expect(retrieved.first['name'], equals('Miniket Rice'));
      expect(retrieved.first['stock'], equals(10.0));
    });

    test('deductLocalProductStock should decrement stock locally', () async {
      final sampleProducts = [
        {'id': 'p100', 'name': 'Sugar', 'stock': 15.0, 'price': 120.0},
      ];

      await OfflineDatabaseService.cacheProducts(sampleProducts);
      await OfflineDatabaseService.deductLocalProductStock('p100', 3.0);

      final retrieved = await OfflineDatabaseService.getCachedProducts();
      expect(retrieved.first['stock'], equals(12.0));
    });

    test('queueOfflineSale and removePendingSale should manage queue', () async {
      final sale1 = {'reference': 'OFF-101', 'totalAmount': 350.0};
      final sale2 = {'reference': 'OFF-102', 'totalAmount': 500.0};

      await OfflineDatabaseService.queueOfflineSale(sale1);
      await OfflineDatabaseService.queueOfflineSale(sale2);

      var queue = await OfflineDatabaseService.getPendingSales();
      expect(queue.length, equals(2));

      await OfflineDatabaseService.removePendingSale('OFF-101');
      queue = await OfflineDatabaseService.getPendingSales();

      expect(queue.length, equals(1));
      expect(queue.first['reference'], equals('OFF-102'));
    });
  });
}
