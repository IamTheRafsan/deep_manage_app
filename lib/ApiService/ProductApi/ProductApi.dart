import 'package:dio/dio.dart';
import 'dart:io';
import 'package:retrofit/http.dart';
import 'package:retrofit/error_logger.dart';
import 'package:deep_manage_app/Model/Product/ProductModel.dart';

part 'ProductApi.g.dart';

@RestApi()
abstract class ProductApi {
  factory ProductApi(Dio dio, {String baseUrl}) = _ProductApi;

  @POST("/product/add")
  Future<ProductModel> addProduct(@Body() Map<String, dynamic> data);

  @GET("/product/view")
  Future<dynamic> getProduct({
    @Query("page") int page = 0,
    @Query("size") int size = 10,
    @Query("searchQuery") String? searchQuery,
    @Query("showDeleted") bool showDeleted = false,
  });

  @GET("/product/view/{id}")
  Future<ProductModel> getProductById(@Path("id") String id);

  @GET("/product/{id}/stock-breakdown")
  Future<dynamic> getProductStockBreakdown(@Path("id") String id);

  @DELETE("/product/delete/{id}")
  Future<void> deleteProduct(@Path("id") String id);

  @PUT("/product/update/{id}")
  Future<void> updateProduct(
    @Path("id") String id,
    @Body() Map<String, dynamic> data,
  );

  @GET("/product/barcode/{barcode}")
  Future<ProductModel> getProductByBarcode(@Path("barcode") String barcode);

  @POST("/product/{id}/image")
  @MultiPart()
  Future<ProductModel> uploadImage(
    @Path("id") String id,
    @Part(name: "file") File file,
  );
}
