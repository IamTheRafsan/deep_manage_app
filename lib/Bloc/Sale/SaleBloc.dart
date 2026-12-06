import 'dart:async';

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
import 'package:deep_manage_app/Service/OfflineSyncService.dart';
import 'package:deep_manage_app/Model/Sale/SaleModel.dart';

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
      // Already known to be offline: save at once instead of waiting on a
      // reachability lookup at the counter.
      final isOnline = ConnectivityService.isCurrentlyOnline &&
          await ConnectivityService.checkConnectivity();
      if (!isOnline) {
        await _saveOffline(event.sale, emit, checkServer: false);
        return;
      }
      try {
        await saleRepository.addSale(event.sale);
        emit(SaleCreated());
        // After successful online sale, check stock levels for each sold product
        _checkLowStockAfterSale(event.sale);
      } catch (e) {
        // Only fall back to offline when the server gave no answer at all.
        // HTTP 4xx/5xx responses (e.g. insufficient stock) must surface as
        // SaleError so the UI can show the rejection message.
        if (e is DioException && e.response == null) {
          // A failed connection never reached the server. A timed-out reply
          // may have been saved there, so sync looks it up before resending.
          final mayHaveArrived = e.type == DioExceptionType.receiveTimeout ||
              e.type == DioExceptionType.sendTimeout ||
              e.type == DioExceptionType.unknown;
          await _saveOffline(event.sale, emit, checkServer: mayHaveArrived);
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

  /// Saves the sale on this phone to sync later, and takes its quantities off
  /// the cached stock so the next offline sale sees what is left.
  Future<void> _saveOffline(
    SaleModel sale,
    Emitter<SaleState> emit, {
    required bool checkServer,
  }) async {
    try {
      await OfflineDatabaseService.queueSale(
        sale.toApiJson(),
        checkServer: checkServer,
        meta: {
          'customerName': sale.customerName,
          'outletName': sale.outletName,
          'total': sale.totalAmount,
        },
      );
    } catch (e) {
      if (kDebugMode) debugPrint('[SaleBloc] could not save sale offline: $e');
      emit(SaleOfflineSaveFailed());
      return;
    }

    try {
      await OfflineDatabaseService.applySaleToCachedStock(sale.outletId, sale.saleItems);
    } catch (_) {
      // The sale itself is safely queued; a stale cached stock figure is not
      // worth failing the sale over.
    }
    await OfflineSyncService.refreshStatus();
    emit(SaleSavedOffline());

    if (checkServer) {
      // The internet may be fine and the server just slow. Give the original
      // request time to finish on the server before looking it up, so it is
      // not sent twice.
      unawaited(Future.delayed(const Duration(seconds: 30), OfflineSyncService.syncNow));
    }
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