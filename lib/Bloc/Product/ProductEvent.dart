import 'dart:io';

abstract class ProductEvent {}

class LoadProduct extends ProductEvent {
  final bool showDeleted;
  final String? searchQuery;
  LoadProduct({this.showDeleted = false, this.searchQuery});
}

class LoadProductById extends ProductEvent {
  final String productId;
  LoadProductById(this.productId);
}

class CreateProduct extends ProductEvent {
  final Map<String, dynamic> data;
  final File? imageFile;
  CreateProduct(this.data, {this.imageFile});
}

class DeleteProduct extends ProductEvent {
  final String productId;
  DeleteProduct(this.productId);
}

class UpdateProduct extends ProductEvent {
  final String productId;
  final Map<String, dynamic> updatedData;
  UpdateProduct(this.productId, this.updatedData);
}

class LoadProductByBarcode extends ProductEvent {
  final String barcode;
  LoadProductByBarcode(this.barcode);
}

class UploadProductImage extends ProductEvent {
  final String productId;
  final File file;
  UploadProductImage(this.productId, this.file);
}

class RestoreProduct extends ProductEvent {
  final String productId;
  RestoreProduct(this.productId);
}
