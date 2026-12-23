import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../models/product.dart';

part 'api_service.g.dart';

@RestApi(baseUrl: 'https://dummyjson.com')
abstract class ApiService {
  factory ApiService(Dio dio, {String? baseUrl}) = _ApiService;
  @GET('/products')
  Future<ProductResponse> getProducts(@Query('limit') int limit);
  @GET('/products/{id}')
  Future<Product> getProduct(@Path('id') int id);
  @GET('/products/search')
  Future<ProductResponse> search(@Query('q') String query, @Query('limit') int limit);
}
