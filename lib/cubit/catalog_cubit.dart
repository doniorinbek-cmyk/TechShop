import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/product.dart';
import '../repositories/product_repository.dart';

enum CatalogStatus { loading, ready, failure }
class CatalogState {
  final CatalogStatus status;
  final List<Product> products;
  final String query, order;
  final String? category;
  const CatalogState({this.status=CatalogStatus.loading, this.products=const [],
      this.query='', this.category, this.order='default'});
  List<Product> get visible => ProductRepository.filter(products, query, category, order);
}
class CatalogCubit extends Cubit<CatalogState> {
  final ProductRepository repository;
  CatalogCubit(this.repository): super(const CatalogState());

  Future<void> load() async {
    emit(CatalogState(status: CatalogStatus.loading, query: state.query, category: state.category, order: state.order));
    try {
      final products = await repository.fetch();
      if (!isClosed) emit(CatalogState(status: CatalogStatus.ready, products: products, query: state.query, category: state.category, order: state.order));
    } catch (_) {
      if (!isClosed) emit(CatalogState(status: CatalogStatus.failure, query: state.query, category: state.category, order: state.order));
    }
  }
  void search(String query) => emit(CatalogState(status: state.status, products: state.products, category: state.category, query: query, order: state.order));
  void category(String? category) => emit(CatalogState(status: state.status, products: state.products, category: category, query: state.query, order: state.order));
  void sort(String order) => emit(CatalogState(status: state.status, products: state.products, category: state.category, query: state.query, order: order));
}
