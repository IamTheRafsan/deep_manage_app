import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:deep_manage_app/Model/TaxRate/TaxRateModel.dart';
import 'package:deep_manage_app/Repository/TaxRateRepository.dart';
import 'package:deep_manage_app/Service/OfflineDatabaseService.dart';
import 'TaxRateEvent.dart';
import 'TaxRateState.dart';

class TaxRateBloc extends Bloc<TaxRateEvent, TaxRateState> {
  final TaxRateRepository taxRateRepository;

  TaxRateBloc({required this.taxRateRepository}) : super(TaxRateInitial()) {
    on<LoadTaxRates>((event, emit) async {
      emit(TaxRateLoading());
      try {
        final taxRates = await taxRateRepository.getTaxRates();
        final filtered = taxRates.where((t) => !t.deleted).toList();
        unawaited(OfflineDatabaseService.cacheList(
            OfflineDatabaseService.taxRates, filtered.map((t) => t.toJson()).toList()));
        emit(TaxRateLoaded(filtered));
      } catch (e) {
        if (OfflineDatabaseService.canServeFromCache(e)) {
          final cached = await OfflineDatabaseService.getCachedList(OfflineDatabaseService.taxRates);
          if (cached.isNotEmpty) {
            emit(TaxRateLoaded(cached.map(TaxRateModel.fromJson).toList()));
            return;
          }
        }
        emit(TaxRateError(e.toString()));
      }
    });

    on<CreateTaxRate>((event, emit) async {
      emit(TaxRateLoading());
      try {
        await taxRateRepository.addTaxRate(event.data);
        emit(TaxRateCreated());
      } catch (e) {
        emit(TaxRateError(e.toString()));
      }
    });

    on<UpdateTaxRate>((event, emit) async {
      emit(TaxRateLoading());
      try {
        await taxRateRepository.updateTaxRate(event.id, event.data);
        emit(TaxRateUpdated());
      } catch (e) {
        emit(TaxRateError(e.toString()));
      }
    });

    on<DeleteTaxRate>((event, emit) async {
      emit(TaxRateLoading());
      try {
        await taxRateRepository.deleteTaxRate(event.id);
        emit(TaxRateDeleted());
      } catch (e) {
        emit(TaxRateError(e.toString()));
      }
    });
  }
}
