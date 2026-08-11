import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../ApiService/RoleApi/RoleApi.dart';
import '../Model/RoleModel/RoleModel.dart';

class RoleRepository {
  final RoleApi roleApi;

  RoleRepository(this.roleApi);

  Future<void> createRole(String name, List<String> permissions) async {
    final data = {
      "name": name,
      "permission": permissions,
    };

    await roleApi.createRole(data);
  }

  Future<List<RoleModel>> getRole(){
    return roleApi.getRole();
  }

  Future<RoleModel> getRoleById(String id){
    return roleApi.getRoleById(id);
  }

  /// Surfaces the server's reason instead of the raw [DioException].
  ///
  /// Deleting a role that people still hold is refused with a sentence naming
  /// them and saying what to do about it. Letting the exception through reached
  /// the snackbar as `DioException [bad response]: … status code of 400 …`,
  /// which tells the owner nothing about why the role would not delete.
  Future<void> deleteRole(String id) async {
    try {
      await roleApi.deleteRole(id);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ??
          e.response?.data['error'] ??
          "Failed to delete role");
    }
  }

  Future<void> updateRole(String id, Map<String, dynamic> data){
    return roleApi.updateRole(id, data);
  }



}