import 'dart:async';

import 'package:deep_manage_app/Model/Product/ProductModel.dart';
import 'package:deep_manage_app/Bloc/Product/ProductEvent.dart';
import 'package:deep_manage_app/Bloc/Product/ProductState.dart';
import 'package:deep_manage_app/Repository/ProductRepository.dart';
import 'package:deep_manage_app/Service/AppSetup.dart';
import 'package:deep_manage_app/Service/OfflineDatabaseService.dart';
import 'package:deep_manage_app/Utility/ErrorHandler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final ProductRepository productRepository;

  ProductBloc({required this.productRepository}) : super(ProductInitial()) {
    on<LoadProduct>((event, emit) async {
      emit(ProductLoading());
      try {
        final products = await productRepository.getAllProducts(
          searchQuery: event.searchQuery,
          showDeleted: event.showDeleted,
        );
        final filteredProducts = event.showDeleted
            ? products
            : products.where((p) => !p.deleted).toList();
        // Only the full active list is the offline copy: a search result or
        // the deleted list would replace it with a subset.
        final query = event.searchQuery?.trim() ?? '';
        if (query.isEmpty && !event.showDeleted) {
          unawaited(OfflineDatabaseService.cacheProducts(
              filteredProducts.map(_toCacheJson).toList()));
        }
        emit(ProductLoaded(filteredProducts));
      } catch (e) {
        if (!event.showDeleted && OfflineDatabaseService.canServeFromCache(e)) {
          final cached = await OfflineDatabaseService.getCachedProducts();
          if (cached.isNotEmpty) {
            final products = cached
                .map(ProductModel.fromJson)
                .where((p) => !p.deleted && _matches(p, event.searchQuery))
                .toList();
            emit(ProductLoaded(products));
            return;
          }
        }
        emit(ProductError(ErrorHandler.parseErrorMessage(e)));
      }
    });

    on<LoadProductById>((event, emit) async {
      emit(ProductLoading());
      try {
        final product = await productRepository.getProductById(event.productId);
        emit(ProductLoadedSingle(product));
      } catch (e) {
        emit(ProductError(ErrorHandler.parseErrorMessage(e)));
      }
    });

    on<CreateProduct>((event, emit) async {
      emit(ProductLoading());
      ProductModel? created;
      try {
        created = await productRepository.addProduct(event.data);
      } catch (e) {
        emit(ProductError(ErrorHandler.parseErrorMessage(e)));
        return;
      }
      if (event.imageFile != null) {
        try {
          created = await productRepository.uploadImage(
            created.id,
            event.imageFile!,
          );
        } catch (e) {
          emit(
            ProductCreatedImageFailed(
              created!,
              "Product created but image upload failed",
            ),
          );
          return;
        }
      }
      emit(ProductCreated(created));
    });

    on<DeleteProduct>((event, emit) async {
      emit(ProductLoading());
      try {
        await productRepository.deleteProduct(event.productId);
        emit(ProductDeleted());
      } catch (e) {
        emit(ProductError(ErrorHandler.parseErrorMessage(e)));
      }
    });

    on<UpdateProduct>((event, emit) async {
      emit(ProductLoading());
      try {
        await productRepository.updateProduct(
          event.productId,
          event.updatedData,
        );
        emit(ProductUpdated());
      } catch (e) {
        emit(ProductError(ErrorHandler.parseErrorMessage(e)));
      }
    });

    on<LoadProductByBarcode>((event, emit) async {
      emit(ProductLoading());
      try {
        final product = await productRepository.getProductByBarcode(
          event.barcode,
        );
        emit(ProductLoadedSingle(product));
      } catch (e) {
        emit(ProductError(ErrorHandler.parseErrorMessage(e)));
      }
    });

    on<UploadProductImage>((event, emit) async {
      emit(ProductLoading());
      try {
        await productRepository.uploadImage(event.productId, event.file);
        emit(ProductUpdated());
      } catch (e) {
        emit(ProductError(ErrorHandler.parseErrorMessage(e)));
      }
    });

    on<RestoreProduct>((event, emit) async {
      emit(ProductLoading());
      try {
        final dio = AppSetup.createDio();
        await dio.put('/trash/product/${event.productId}/restore');
        emit(ProductRestored());
      } catch (e) {
        emit(ProductError(ErrorHandler.parseErrorMessage(e)));
      }
    });
  }

  /// [ProductModel.toJson] leaves out the brand and category names, which the
  /// product list shows; keep them so offline lists look the same.
  static Map<String, dynamic> _toCacheJson(ProductModel p) => {
        ...p.toJson(),
        if (p.brandName != null) 'brand_name': p.brandName,
        if (p.categoryName != null) 'category_name': p.categoryName,
      };

  /// Local stand-in for the server search while offline.
  static bool _matches(ProductModel p, String? query) {
    final q = query?.trim().toLowerCase() ?? '';
    if (q.isEmpty) return true;
    return p.name.toLowerCase().contains(q) ||
        p.code.toLowerCase().contains(q) ||
        (p.barcode?.toLowerCase().contains(q) ?? false);
  }
}
