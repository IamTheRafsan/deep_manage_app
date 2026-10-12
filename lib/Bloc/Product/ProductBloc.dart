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
        // Cache fetched products locally for offline availability
        await OfflineDatabaseService.cacheProducts(
            filteredProducts.map((p) => p.toJson()).toList());
        emit(ProductLoaded(filteredProducts));
      } catch (e) {
        // Fallback to offline cached products if network fails
        final cached = await OfflineDatabaseService.getCachedProducts();
        if (cached.isNotEmpty) {
          final cachedProducts = cached.map((j) => ProductModel.fromJson(j)).toList();
          final filtered = event.showDeleted
              ? cachedProducts
              : cachedProducts.where((p) => !p.deleted).toList();
          emit(ProductLoaded(filtered));
        } else {
          emit(ProductError(ErrorHandler.parseErrorMessage(e)));
        }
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
}
