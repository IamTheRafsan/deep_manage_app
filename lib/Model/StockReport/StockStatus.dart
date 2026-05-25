import 'dart:ui';

import 'package:flutter/material.dart';

enum StockStatus {
  inStock,
  lowStock,
  outOfStock;

  String get displayName {
    switch (this) {
      case StockStatus.inStock:
        return 'In Stock';
      case StockStatus.lowStock:
        return 'Low Stock';
      case StockStatus.outOfStock:
        return 'Out of Stock';
    }
  }

  Color get color {
    switch (this) {
      case StockStatus.inStock:
        return Colors.green;
      case StockStatus.lowStock:
        return Colors.orange;
      case StockStatus.outOfStock:
        return Colors.red;
    }
  }

  IconData get icon {
    switch (this) {
      case StockStatus.inStock:
        return Icons.check_circle_outline;
      case StockStatus.lowStock:
        return Icons.warning_amber_outlined;
      case StockStatus.outOfStock:
        return Icons.remove_circle_outline;
    }
  }

  static StockStatus fromString(String value) {
    switch (value) {
      case 'IN_STOCK':
        return StockStatus.inStock;
      case 'LOW_STOCK':
        return StockStatus.lowStock;
      case 'OUT_OF_STOCK':
        return StockStatus.outOfStock;
      default:
        return StockStatus.outOfStock;
    }
  }
}