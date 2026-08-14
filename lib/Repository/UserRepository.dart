import 'package:deep_manage_app/Model/User/UserModel.dart';
import 'package:dio/dio.dart';

import '../ApiService/UserApi/UserApi.dart';
import 'package:deep_manage_app/Model/PaginatedResponse.dart';

class UserRepository {
  final UserApi userApi;

  UserRepository({required this.userApi});

  //Create new user
  Future<void> addUser({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String gender,
    required String mobile,
    required String country,
    required String city,
    required String address,
    required List<String> roleId,
    List<int>? warehouse,
    List<int>? outlet,
  }) async {
    final data = {
      "firstName": firstName,
      "lastName": lastName,
      "email": email,
      "password": password,
      "gender": gender,
      "mobile": mobile,
      "country": country,
      "city": city,
      "address": address,
      "role_id": roleId,
      "warehouse": warehouse,
      "outlet": outlet,
    };

    await userApi.addUser(data);
  }

  //View all the users
  Future<PaginatedResponse<UserModel>> getUser({
    int page = 0,
    int size = 10,
    String? searchQuery,
    bool showDeleted = false,
  }) async {
    final response = await userApi.getUser(
      page: page,
      size: size,
      searchQuery: searchQuery,
      showDeleted: showDeleted,
    );
    return PaginatedResponse.fromJson(
      response,
      (json) => UserModel.fromJson(json),
    );
  }

  // Aggregates every page so the users list keeps showing all records
  // against the now-paginated backend endpoint.
  Future<List<UserModel>> getAllUsers({
    String? searchQuery,
    bool showDeleted = false,
  }) async {
    final List<UserModel> all = [];
    int page = 0;
    const int size = 100;
    while (true) {
      final response = await getUser(
        page: page,
        size: size,
        searchQuery: searchQuery,
        showDeleted: showDeleted,
      );
      all.addAll(response.content);
      if (response.last || response.content.isEmpty) {
        break;
      }
      page++;
    }
    return all;
  }

  //View user by id
  Future<UserModel> getUserById(String id) {
    return userApi.getUserById(id);
  }

  //delete user by id
  Future<void> deleteUser(String id) {
    return userApi.deleteUser(id);
  }

  Future<void> updateUser(String id, Map<String, dynamic> data) {
    return userApi.updateUser(id, data);
  }

  //Change password for logged-in user
  Future<void> changePassword(Map<String, dynamic> passwordData) async {
    await userApi.changePassword(passwordData);
  }

  /// Sets another user's password, for an admin whose staff member is locked out.
  ///
  /// The server's message is what carries the reason — the password rules it
  /// rejected, or that the person has been deleted. Letting the [DioException]
  /// through would put `DioException [bad response]: … status code of 400` in
  /// front of someone retyping a password, which says nothing about which rule
  /// they missed.
  Future<void> resetPassword(String id, String newPassword) async {
    try {
      await userApi.resetPassword(id, {"newPassword": newPassword});
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ??
          e.response?.data['error'] ??
          "Failed to reset password");
    }
  }

  Future<void> restoreUser(String id) async {
    await userApi.restoreUser(id);
  }
}
