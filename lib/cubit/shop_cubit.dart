import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product.dart';
import '../services/firebase_service.dart';

class ShopState {
  final List<Product> favorites;
  final List<CartItem> cart;
  final String language, name, phone;
  final bool dark;
  const ShopState({this.favorites = const [], this.cart = const [], this.language = 'ru',
    this.name = '', this.phone = '', this.dark = false});
  double get total => cart.fold(0.0, (sum, item) => sum + item.total);
  int get count => cart.fold(0, (sum, item) => sum + item.quantity);
  bool isFavorite(int id) => favorites.any((p) => p.id == id);
  ShopState copyWith({List<Product>? favorites, List<CartItem>? cart, String? language,
    String? name, String? phone, bool? dark}) => ShopState(
    favorites: favorites ?? this.favorites, cart: cart ?? this.cart,
    language: language ?? this.language, name: name ?? this.name,
    phone: phone ?? this.phone, dark: dark ?? this.dark);
}
class ShopCubit extends Cubit<ShopState> {
  final SharedPreferences preferences;
  final FirebaseService? remote;
  ShopCubit(this.preferences, {this.remote}): super(_restore(preferences));

  Future<void> loadRemote() async {
    if (remote == null) return;
    try {
      final results = await Future.wait([remote!.loadFavorites(), remote!.loadCart(), remote!.loadProfile()]);
      emit(state.copyWith(favorites: results[0] as List<Product>, cart: results[1] as List<CartItem>, name: (results[2] as Map<String, String>)['name'], phone: (results[2] as Map<String, String>)['phone']));
    } catch (_) {}
  }

  static ShopState _restore(SharedPreferences pref) {
    List<T> read<T>(String key, T Function(Map<String, dynamic>) parse) {
      try {
        return (jsonDecode(pref.getString(key) ?? '[]') as List)
            .map((item) => parse(item as Map<String, dynamic>)).toList();
      } catch (_) { return []; }
    }
    final language = pref.getString('language') ?? 'ru';
    return ShopState(favorites: read('favorites', Product.fromJson),
      cart: read('cart', CartItem.fromJson),
      language: ['ru','kk','en'].contains(language) ? language : 'ru',
      dark: pref.getBool('dark') ?? false, name: pref.getString('name') ?? '',
      phone: pref.getString('phone') ?? '');
  }
  void toggleFavorite(Product p) {
    final items = [...state.favorites];
    if (state.isFavorite(p.id)) { items.removeWhere((x) => x.id == p.id); } else { items.add(p); }
    emit(state.copyWith(favorites: items));
    preferences.setString('favorites', jsonEncode(items.map((x) => x.toJson()).toList()));
    remote?.setFavorite(p, !state.isFavorite(p.id));
  }
  void add(Product p) {
    final index = state.cart.indexWhere((x) => x.product.id == p.id);
    final items = [...state.cart];
    if (index < 0) { items.add(CartItem(p,1)); }
    else { items[index] = CartItem(p, items[index].quantity + 1); }
    _cart(items);
    remote?.setCart(items.last);
  }
  void setQuantity(int id, int count) {
    final items = [...state.cart];
    final index = items.indexWhere((x) => x.product.id == id);
    if (index < 0) return;
    final current = items[index];
    if (count <= 0) { items.removeAt(index); } else {
      items[index] = CartItem(items[index].product, count);
    }
    _cart(items);
    if (count <= 0) { remote?.removeCart(id); } else { remote?.setCart(CartItem(current.product, count)); }
  }
  void _cart(List<CartItem> items) {
    emit(state.copyWith(cart: items));
    preferences.setString('cart', jsonEncode(items.map((x) => x.toJson()).toList()));
  }
  void setLanguage(String language) {
    if (!['ru','kk','en'].contains(language)) return;
    emit(state.copyWith(language: language)); preferences.setString('language', language);
  }
  void setDark(bool dark) {
    emit(state.copyWith(dark: dark)); preferences.setBool('dark', dark);
  }
  void saveProfile(String name, String phone) {
    emit(state.copyWith(name:name, phone:phone));
    preferences.setString('name', name); preferences.setString('phone', phone);
    remote?.saveProfile(name: name, phone: phone);
  }
  void clearUserData() {
    emit(state.copyWith(favorites: const [], cart: const [], name: '', phone: ''));
    preferences.remove('favorites'); preferences.remove('cart'); preferences.remove('name'); preferences.remove('phone');
  }
}
