import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    PackageInfo.setMockInitialValues(
      appName: 'ShopAide',
      packageName: 'com.aloq.shopaide',
      version: '1.0.0',
      buildNumber: '4',
      buildSignature: '',
    );
  });

  group('AppVersionService PackageInfo Tests', () {
    test('PackageInfo should retrieve mock app version and build number', () async {
      final info = await PackageInfo.fromPlatform();

      expect(info.appName, equals('ShopAide'));
      expect(info.version, equals('1.0.0'));
      expect(info.buildNumber, equals('4'));
      expect(info.packageName, equals('com.aloq.shopaide'));
    });
  });
}
