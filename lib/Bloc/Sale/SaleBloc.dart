import 'package:deep_manage_app/Bloc/Sale/SaleEvent.dart';
import 'package:deep_manage_app/Bloc/Sale/SaleState.dart';
import 'package:deep_manage_app/Repository/SaleRepository.dart';
import 'package:deep_manage_app/Utility/ErrorHandler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SaleBloc extends Bloc<SaleEvent, SaleState> {
  final SaleRepository saleRepository;

  SaleBloc({required this.saleRepository}) : super(SaleInitial()) {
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
      try {
        await saleRepository.addSale(event.sale);
        emit(SaleCreated());
      } catch (e) {
        emit(SaleError(ErrorHandler.parseErrorMessage(e)));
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
}