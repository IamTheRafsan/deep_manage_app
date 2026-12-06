import '../../Utility/ErrorHandler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Repository/RoleRepository.dart';
import '../../Service/ConnectivityService.dart';
import 'RoleEvent.dart';
import 'RoleState.dart';

class RoleBloc extends Bloc<RoleEvent, RoleState> {
  final RoleRepository roleRepository;

  RoleBloc({required this.roleRepository}) : super(RoleInitial()) {
    on<LoadRoles>((event, emit) async {
      emit(RoleLoading());
      try {
        final roles = await roleRepository.getRole();
        emit(RoleLoaded(roles));
      } catch (e) {
        emit(RoleError(_cleanError(e)));
      }
    });

    on<LoadRoleById>((event, emit) async {
      emit(RoleLoading());
      try {
        final role = await roleRepository.getRoleById(event.roleId);
        emit(RoleLoadedSingle(role));
      } catch (e) {
        emit(RoleError(_cleanError(e)));
      }
    });

    on<DeleteRoleById>((event, emit) async {
      emit(RoleLoading());
      try {
        await roleRepository.deleteRole(event.roleId);
        emit(RoleDeleted());
      } catch (e) {
        emit(RoleError(_cleanError(e)));
      }
    });

    on<UpdateRoleById>((event, emit) async {
      emit(RoleLoading());
      try {
        await roleRepository.updateRole(event.roleId, event.updatedData);
        emit(RoleUpdated());
      } catch (e) {
        emit(RoleError(_cleanError(e)));
      }
    });
  }

  String _cleanError(dynamic e) {
    if (ConnectivityService.isConnectionError(e)) {
      ConnectivityService.reportRequestFailure();
    }
    return ErrorHandler.parseErrorMessage(e);
  }
}
