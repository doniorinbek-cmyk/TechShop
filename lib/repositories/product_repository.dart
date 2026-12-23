import '../models/product.dart';
import '../services/api_service.dart';

class ProductRepository {
  final ApiService api;
  ProductRepository(this.api);
  static const categories = {'smartphones', 'laptops', 'tablets', 'mobile-accessories'};

  Future<List<Product>> fetch() async {
    final response = await api.getProducts(0);
    return response.products.where((p) => categories.contains(p.category)).toList();
  }
  static List<Product> filter(List<Product> products, String query, String? category, String order) {
    final q = query.trim().toLowerCase();
    final result = products.where((p) =>
      (category == null || p.category == category) &&
      (p.title.toLowerCase().contains(q) || p.description.toLowerCase().contains(q))).toList();
    if (order == 'low') result.sort((a,b) => a.price.compareTo(b.price));
    if (order == 'high') result.sort((a,b) => b.price.compareTo(a.price));
    if (order == 'rating') result.sort((a,b) => b.rating.compareTo(a.rating));
    return result;
  }
}
