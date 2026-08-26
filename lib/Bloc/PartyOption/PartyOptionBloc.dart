import 'package:deep_manage_app/Bloc/PartyOption/PartyOptionEvent.dart';
import 'package:deep_manage_app/Bloc/PartyOption/PartyOptionState.dart';

import 'package:deep_manage_app/Repository/PartyOptionRepository.dart';

import 'package:flutter_bloc/flutter_bloc.dart';

/// Shared bloc for the report party pickers. Each report screen creates its own
/// instance locally and dispatches either [LoadCustomerParties] or
/// [LoadSupplierParties]; the loaded list is the distinct set of parties that
/// have transacted, not the full user list.
class PartyOptionBloc extends Bloc<PartyOptionEvent, PartyOptionState> {
  final PartyOptionRepository partyOptionRepository;

  PartyOptionBloc({
    required this.partyOptionRepository,
  }) : super(PartyOptionInitial()) {
    on<LoadCustomerParties>(_loadCustomers);
    on<LoadSupplierParties>(_loadSuppliers);
  }

  Future<void> _loadCustomers(
    LoadCustomerParties event,
    Emitter<PartyOptionState> emit,
  ) async {
    emit(PartyOptionLoading());

    try {
      final parties = await partyOptionRepository.getCustomers();
      emit(PartyOptionLoaded(parties));
    } catch (e) {
      emit(PartyOptionError("Failed to load customers"));
    }
  }

  Future<void> _loadSuppliers(
    LoadSupplierParties event,
    Emitter<PartyOptionState> emit,
  ) async {
    emit(PartyOptionLoading());

    try {
      final parties = await partyOptionRepository.getSuppliers();
      emit(PartyOptionLoaded(parties));
    } catch (e) {
      emit(PartyOptionError("Failed to load suppliers"));
    }
  }
}
