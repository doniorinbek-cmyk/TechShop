import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../models/product.dart';

@RestApi(baseUrl: 'https://dummyjson.com')
class ApiService {
  final Dio dio;
  final String baseUrl;
  ApiService(this.dio, {String? baseUrl}) : baseUrl = baseUrl ?? 'https://dummyjson.com';
  Future<ProductResponse> getProducts(int limit) async => ProductResponse.fromJson(
      (await dio.get('$baseUrl/products', queryParameters: {'limit': limit})).data as Map<String, dynamic>);
  Future<Product> getProduct(int id) async => Product.fromJson(
      (await dio.get('$baseUrl/products/$id')).data as Map<String, dynamic>);
  Future<ProductResponse> search(String query, int limit) async => ProductResponse.fromJson(
      (await dio.get('$baseUrl/products/search', queryParameters: {'q': query, 'limit': limit})).data as Map<String, dynamic>);
}
