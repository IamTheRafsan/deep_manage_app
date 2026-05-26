import 'package:equatable/equatable.dart';

import '../../Model/StockReport/ProductStockModel.dart';

abstract class ProductOverviewState extends Equatable {
  const ProductOverviewState();

  @override
  List<Object?> get props => [];
}

class OverviewInitial extends ProductOverviewState {
  const OverviewInitial();
}

class OverviewLoading extends ProductOverviewState {
  const OverviewLoading();
}

class OverviewLoaded extends ProductOverviewState {
  final List<ProductStockModel> products;
  final bool hasMore;
  final int totalProducts;

  const OverviewLoaded({
    required this.products,
    this.hasMore = false,
    this.totalProducts = 0,
  });

  @override
  List<Object?> get props => [products, hasMore, totalProducts];
}

class OverviewError extends ProductOverviewState {
  final String message;

  const OverviewError(this.message);

  @override
  List<Object?> get props => [message];
}