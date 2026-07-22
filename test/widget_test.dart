import 'package:flutter_test/flutter_test.dart';

import 'package:deep_manage_app/Model/PaginatedResponse.dart';

void main() {
  group('PaginatedResponse.fromJson', () {
    Map<String, dynamic> item(int id) => {'id': id};

    test('parses classic flat Spring page shape', () {
      final response = PaginatedResponse.fromJson({
        'content': [item(1), item(2)],
        'totalPages': 5,
        'totalElements': 42,
        'size': 10,
        'number': 0,
        'last': false,
        'first': true,
        'empty': false,
      }, (json) => json['id'] as int);

      expect(response.content, [1, 2]);
      expect(response.totalPages, 5);
      expect(response.totalElements, 42);
      expect(response.last, isFalse);
      expect(response.first, isTrue);
    });

    test('parses via_dto nested page shape', () {
      final response = PaginatedResponse.fromJson({
        'content': [item(1)],
        'page': {
          'size': 10,
          'number': 4,
          'totalElements': 42,
          'totalPages': 5,
        },
      }, (json) => json['id'] as int);

      expect(response.content, [1]);
      expect(response.totalPages, 5);
      expect(response.totalElements, 42);
      expect(response.number, 4);
      expect(response.last, isTrue);
      expect(response.first, isFalse);
    });

    test('handles empty response safely', () {
      final response =
          PaginatedResponse.fromJson({}, (json) => json['id'] as int);

      expect(response.content, isEmpty);
      expect(response.empty, isTrue);
      expect(response.last, isTrue);
    });
  });
}
