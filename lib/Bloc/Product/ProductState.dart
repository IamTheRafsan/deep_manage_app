import 'package:deep_manage_app/Model/Product/ProductModel.dart';

abstract class ProductState {}

class ProductInitial extends ProductState {}

class ProductLoading extends ProductState {}

class ProductLoaded extends ProductState {
  final List<ProductModel> products;
  ProductLoaded(this.products);
}

class ProductLoadedSingle extends ProductState {
  final ProductModel product;
  ProductLoadedSingle(this.product);
}

class ProductCreated extends ProductState {
  final ProductModel? product;
  ProductCreated([this.product]);
}

class ProductCreatedImageFailed extends ProductState {
  final ProductModel product;
  final String message;
  ProductCreatedImageFailed(this.product, this.message);
}

class ProductDeleted extends ProductState {}

class ProductRestored extends ProductState {}

class ProductUpdated extends ProductState {}

class ProductError extends ProductState {
  final String message;
  ProductError(this.message);
}