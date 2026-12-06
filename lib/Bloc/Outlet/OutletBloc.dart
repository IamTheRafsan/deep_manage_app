// lib/Bloc/Outlet/OutletBloc.dart
import 'dart:async';

import 'package:deep_manage_app/Bloc/Outlet/OutletEvent.dart';
import 'package:deep_manage_app/Bloc/Outlet/OutletState.dart';
import 'package:deep_manage_app/Model/Outlet/OutletModel.dart';
import 'package:deep_manage_app/Repository/OutletRepository.dart';
import 'package:deep_manage_app/Service/OfflineDatabaseService.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OutletBloc extends Bloc<OutletEvent, OutletState> {
  final OutletRepository outletRepository;

  OutletBloc({required this.outletRepository}) : super(OutletInitial()) {
    on<LoadOutlet>((event, emit) async {
      emit(OutletLoading());
      try {
        final outlets = await outletRepository.getOutlet();
        // The full list is the offline copy; the filter is applied on read.
        unawaited(OfflineDatabaseService.cacheList(
            OfflineDatabaseService.outlets, outlets.map(_toCacheJson).toList()));
        // Filter deleted outlets if needed
        final filteredOutlets = event.showDeleted
            ? outlets
            : outlets.where((o) => !o.deleted).toList();
        emit(OutletLoaded(filteredOutlets));
      } catch (e) {
        if (OfflineDatabaseService.canServeFromCache(e)) {
          final cached = await OfflineDatabaseService.getCachedList(OfflineDatabaseService.outlets);
          if (cached.isNotEmpty) {
            final outlets = cached
                .map(OutletModel.fromJson)
                .where((o) => event.showDeleted || !o.deleted)
                .toList();
            emit(OutletLoaded(outlets));
            return;
          }
        }
        emit(OutletError(e.toString()));
      }
    });

    on<LoadOutletById>((event, emit) async {
      emit(OutletLoading());
      try {
        final outlet = await outletRepository.getOutletById(event.outletId);
        emit(OutletLoadedSingle(outlet));
      } catch (e) {
        emit(OutletError(e.toString()));
      }
    });

    on<CreateOutlet>((event, emit) async {
      emit(OutletLoading());
      try {
        await outletRepository.addOutlet(event.data);
        emit(OutletCreated());
      } catch (e) {
        emit(OutletError(e.toString()));
      }
    });

    on<DeleteOutlet>((event, emit) async {
      emit(OutletLoading());
      try {
        await outletRepository.deleteOutlet(event.outletId);
        emit(OutletDeleted());
      } catch (e) {
        emit(OutletError(e.toString()));
      }
    });

    on<UpdateOutlet>((event, emit) async {
      emit(OutletLoading());
      try {
        await outletRepository.updateOutlet(
          event.outletId,
          event.updatedData,
        );
        emit(OutletUpdated());
      } catch (e) {
        emit(OutletError(e.toString()));
      }
    });
  }

  /// [OutletModel.toJson] keeps only the warehouse id; keep its name too so
  /// offline lists look the same.
  static Map<String, dynamic> _toCacheJson(OutletModel o) => {
        ...o.toJson(),
        'warehouse': {'id': o.warehouseId, 'name': o.warehouseName},
      };
}