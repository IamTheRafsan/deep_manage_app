import 'package:deep_manage_app/Model/User/UserModel.dart';
import 'package:dio/dio.dart';
import 'package:retrofit/http.dart';
import 'package:retrofit/error_logger.dart';

part 'UserApi.g.dart';

@RestApi()
abstract class UserApi {
  factory UserApi(Dio dio, {String baseUrl}) = _UserApi;

  @POST("/user/add")
  Future<void> addUser(@Body() Map<String, dynamic> data);

  @GET("/user/view")
  Future<dynamic> getUser({
    @Query("page") int page = 0,
    @Query("size") int size = 10,
    @Query("searchQuery") String? searchQuery,
    @Query("showDeleted") bool showDeleted = false,
  });

  @GET("/user/view/{id}")
  Future<UserModel> getUserById(@Path("id") String id);

  @DELETE("/user/delete/{id}")
  Future<void> deleteUser(@Path("id") String id);

  @PUT("/user/update/{id}")
  Future<void> updateUser(
    @Path("id") String id,
    @Body() Map<String, dynamic> data,
  );

  @PUT("/user/change-password")
  Future<void> changePassword(@Body() Map<String, dynamic> data);

  /// Sets someone else's password, for an admin. Separate from
  /// [changePassword], which is your own and needs the current one.
  @PUT("/user/reset-password/{id}")
  Future<void> resetPassword(
    @Path("id") String id,
    @Body() Map<String, dynamic> data,
  );

  @PUT("/trash/user/{id}/restore")
  Future<void> restoreUser(@Path("id") String id);
}
