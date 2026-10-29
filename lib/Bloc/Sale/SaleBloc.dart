import 'package:deep_manage_app/Bloc/Sale/SaleEvent.dart';
import 'package:deep_manage_app/Bloc/Sale/SaleState.dart';
import 'package:deep_manage_app/Repository/ProductRepository.dart';
import 'package:deep_manage_app/Repository/SaleRepository.dart';
import 'package:deep_manage_app/Service/LocalNotificationService.dart';
import 'package:deep_manage_app/Utility/ErrorHandler.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:deep_manage_app/Service/OfflineDatabaseService.dart';
import 'package:deep_manage_app/Service/ConnectivityService.dart';

class SaleBloc extends Bloc<SaleEvent, SaleState> {
  final SaleRepository saleRepository;
  final ProductRepository productRepository;

  SaleBloc({
    required this.saleRepository,
    required this.productRepository,
  }) : super(SaleInitial()) {
    on<LoadSales>((event, emit) async {
      emit(SaleLoading());
      try {
        final sales = await saleRepository.getAllSales();
        // Filter deleted sales if needed
        final filteredSales = event.showDeleted
            ? sales
            : sales.where((s) => !s.deleted).toList();
        emit(SaleLoaded(filteredSales));
      } catch (e) {
        emit(SaleError(ErrorHandler.parseErrorMessage(e)));
      }
    });

    on<LoadSaleById>((event, emit) async {
      emit(SaleLoading());
      try {
        final sale = await saleRepository.getSaleById(event.saleId);
        emit(SaleLoadedSingle(sale));
      } catch (e) {
        emit(SaleError(ErrorHandler.parseErrorMessage(e)));
      }
    });

    on<CreateSale>((event, emit) async {
      emit(SaleLoading());
      final isOnline = await ConnectivityService.checkConnectivity();
      if (!isOnline) {
        // Handle Offline POS Sale creation
        await _processOfflineSale(event.sale);
        emit(SaleCreated());
        return;
      }
      try {
        await saleRepository.addSale(event.sale);
        emit(SaleCreated());
        // After successful online sale, check stock levels for each sold product
        _checkLowStockAfterSale(event.sale);
      } catch (e) {
        // Only fall back to offline for genuine network / connectivity errors.
        // HTTP 4xx/5xx responses from the server (e.g. insufficient stock) must
        // surface as SaleError so the UI can show the rejection message.
        bool isNetworkError = false;
        if (e is DioException) {
          isNetworkError = e.response == null ||
              e.type == DioExceptionType.connectionError ||
              e.type == DioExceptionType.connectionTimeout ||
              e.type == DioExceptionType.receiveTimeout ||
              e.type == DioExceptionType.sendTimeout;
        }
        if (isNetworkError) {
          await _processOfflineSale(event.sale);
          emit(SaleCreated());
        } else {
          emit(SaleError(ErrorHandler.parseErrorMessage(e)));
        }
      }
    });

    on<DeleteSale>((event, emit) async {
      emit(SaleLoading());
      try {
        await saleRepository.deleteSale(event.saleId);
        emit(SaleDeleted());
      } catch (e) {
        emit(SaleError(ErrorHandler.parseErrorMessage(e)));
      }
    });

    on<UpdateSale>((event, emit) async {
      emit(SaleLoading());
      try {
        await saleRepository.updateSale(event.saleId, event.sale);
        emit(SaleUpdated());
      } catch (e) {
        emit(SaleError(ErrorHandler.parseErrorMessage(e)));
      }
    });

    on<RestoreSale>((event, emit) async {
      emit(SaleLoading());
      try {
        await saleRepository.restoreSale(event.saleId);
        emit(SaleRestored());
      } catch (e) {
        emit(SaleError(ErrorHandler.parseErrorMessage(e)));
      }
    });
  }

  Future<void> _processOfflineSale(dynamic sale) async {
    for (var item in sale.saleItems) {
      final pId = item['productId']?.toString() ?? item['product_id']?.toString();
      final qty = (item['quantity'] ?? item['qty'] ?? 1.0) as num;
      if (pId != null) {
        await OfflineDatabaseService.deductLocalProductStock(pId, qty.toDouble());
      }
    }
    await OfflineDatabaseService.queueOfflineSale(sale.toApiJson());
  }

  /// Fires low-stock alerts for any product sold whose stock falls at or below threshold.
  /// Runs asynchronously in the background without affecting the sale flow.
  void _checkLowStockAfterSale(dynamic sale) async {
    try {
      for (var item in sale.saleItems) {
        final pId = item['productId']?.toString() ?? item['product_id']?.toString();
        if (pId == null) continue;
        try {
          final product = await productRepository.getProductById(pId);
          if (kDebugMode) {
            print('[LowStock] ${product.name} current stock: ${product.stock}');
          }
          await LocalNotificationService.checkAndShowLowStockAlert(
            productName: product.name,
            currentStock: product.stock,
            unit: product.unitOfMeasure ?? '',
          );
        } catch (e) {
          // Skip individual product fetch errors silently
          if (kDebugMode) print('[LowStock] fetch error for $pId: $e');
        }
      }
    } catch (e) {
      if (kDebugMode) print('[LowStock] _checkLowStockAfterSale error: $e');
    }
  }
}