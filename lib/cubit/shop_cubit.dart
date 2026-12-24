
import 'dart:async';
import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/product.dart';
import '../services/firebase_service.dart';

class ShopState {
  final List<Product> favorites;
  final List<CartItem> cart;
  final String language;
  final String name;
  final String phone;
  final bool dark;
  final String? syncError;

  const ShopState({
    this.favorites = const [],
    this.cart = const [],
    this.language = 'ru',
    this.name = '',
    this.phone = '',
    this.dark = false,
    this.syncError,
  });

  double get total => cart.fold(
        0.0,
        (sum, item) => sum + item.total,
      );

  int get count => cart.fold(
        0,
        (sum, item) => sum + item.quantity,
      );

  bool isFavorite(int id) {
    return favorites.any((product) => product.id == id);
  }

  ShopState copyWith({
    List<Product>? favorites,
    List<CartItem>? cart,
    String? language,
    String? name,
    String? phone,
    bool? dark,
    String? syncError,
    bool clearSyncError = false,
  }) {
    return ShopState(
      favorites: favorites ?? this.favorites,
      cart: cart ?? this.cart,
      language: language ?? this.language,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      dark: dark ?? this.dark,
      syncError: clearSyncError ? null : syncError ?? this.syncError,
    );
  }
}

class ShopCubit extends Cubit<ShopState> {
  final SharedPreferences preferences;
  final FirebaseService? remote;

  int _loadGeneration = 0;

  ShopCubit(
    this.preferences, {
    this.remote,
  }) : super(_restore(preferences));

  Future<void> loadRemote() async {
    if (remote == null) return;

    final uid = remote!.currentUserId;

    if (uid == null) return;

    final generation = ++_loadGeneration;

    try {
      final results = await Future.wait([
        remote!.loadFavorites(),
        remote!.loadCart(),
        remote!.loadProfile(),
      ]);

      if (isClosed ||
          generation != _loadGeneration ||
          remote!.currentUserId != uid) {
        return;
      }

      final favorites = results[0] as List<Product>;
      final cart = results[1] as List<CartItem>;
      final profile = results[2] as Map<String, String>;

      emit(state.copyWith(
        favorites: favorites,
        cart: cart,
        name: profile['name'] ?? '',
        phone: profile['phone'] ?? '',
        clearSyncError: true,
      ));

      await _saveLocalUserData(
        favorites: favorites,
        cart: cart,
        name: profile['name'] ?? '',
        phone: profile['phone'] ?? '',
      );
    } catch (e) {
      if (isClosed || generation != _loadGeneration) return;

      emit(state.copyWith(
        syncError: 'Ошибка загрузки данных из Firebase: $e',
      ));
    }
  }

  static ShopState _restore(SharedPreferences pref) {
    List<T> read<T>(
      String key,
      T Function(Map<String, dynamic>) parse,
    ) {
      try {
        final decoded = jsonDecode(
          pref.getString(key) ?? '[]',
        ) as List;

        return decoded.map((item) {
          return parse(item as Map<String, dynamic>);
        }).toList();
      } catch (_) {
        return [];
      }
    }

    final language = pref.getString('language') ?? 'ru';

    return ShopState(
      favorites: read('favorites', Product.fromJson),
      cart: read('cart', CartItem.fromJson),
      language: ['ru', 'kk', 'en'].contains(language)
          ? language
          : 'ru',
      dark: pref.getBool('dark') ?? false,
      name: pref.getString('name') ?? '',
      phone: pref.getString('phone') ?? '',
    );
  }

  Future<void> _saveLocalUserData({
    required List<Product> favorites,
    required List<CartItem> cart,
    required String name,
    required String phone,
  }) async {
    await preferences.setString(
      'favorites',
      jsonEncode(
        favorites.map((product) => product.toJson()).toList(),
      ),
    );

    await preferences.setString(
      'cart',
      jsonEncode(
        cart.map((item) => item.toJson()).toList(),
      ),
    );

    await preferences.setString('name', name);
    await preferences.setString('phone', phone);
  }

  Future<void> _syncRemote(
    Future<void> Function() action,
  ) async {
    if (remote == null) return;

    final uid = remote!.currentUserId;

    if (uid == null) return;

    try {
      await action();

      if (isClosed || remote!.currentUserId != uid) return;

      emit(state.copyWith(clearSyncError: true));
    } catch (e) {
      if (isClosed || remote!.currentUserId != uid) return;

      emit(state.copyWith(
        syncError: 'Ошибка синхронизации с Firebase: $e',
      ));
    }
  }

  void toggleFavorite(Product product) {
    final items = [...state.favorites];
    final enabled = !state.isFavorite(product.id);

    if (enabled) {
      items.add(product);
    } else {
      items.removeWhere((item) => item.id == product.id);
    }

    emit(state.copyWith(favorites: items));

    unawaited(
      preferences.setString(
        'favorites',
        jsonEncode(
          items.map((item) => item.toJson()).toList(),
        ),
      ),
    );

    if (remote != null) {
      unawaited(
        _syncRemote(
          () => remote!.setFavorite(product, enabled),
        ),
      );
    }
  }

  void add(Product product) {
    final items = [...state.cart];

    final index = items.indexWhere(
      (item) => item.product.id == product.id,
    );

    if (index < 0) {
      items.add(CartItem(product, 1));
    } else {
      items[index] = CartItem(
        product,
        items[index].quantity + 1,
      );
    }

    final updatedItem = items.firstWhere(
      (item) => item.product.id == product.id,
    );

    _cart(items);

    if (remote != null) {
      unawaited(
        _syncRemote(
          () => remote!.setCart(updatedItem),
        ),
      );
    }
  }

  void setQuantity(int id, int count) {
    final items = [...state.cart];

    final index = items.indexWhere(
      (item) => item.product.id == id,
    );

    if (index < 0) return;

    final current = items[index];

    if (count <= 0) {
      items.removeAt(index);
    } else {
      items[index] = CartItem(
        current.product,
        count,
      );
    }

    _cart(items);

    if (remote == null) return;

    if (count <= 0) {
      unawaited(
        _syncRemote(
          () => remote!.removeCart(id),
        ),
      );
    } else {
      unawaited(
        _syncRemote(
          () => remote!.setCart(
            CartItem(current.product, count),
          ),
        ),
      );
    }
  }

  void _cart(List<CartItem> items) {
    emit(state.copyWith(cart: items));

    unawaited(
      preferences.setString(
        'cart',
        jsonEncode(
          items.map((item) => item.toJson()).toList(),
        ),
      ),
    );
  }

  Future<String> checkout({
    required String name,
    required String phone,
    required String address,
  }) async {
    if (remote == null) {
      throw StateError('Firebase не подключён');
    }

    if (state.cart.isEmpty) {
      throw StateError('Корзина пуста');
    }

    final items = List<CartItem>.from(state.cart);

    final orderId = await remote!.createOrder(
      items: items,
      name: name,
      phone: phone,
      address: address,
    );

    if (isClosed) return orderId;

    emit(state.copyWith(
      cart: const [],
      name: name.trim(),
      phone: phone.trim(),
      clearSyncError: true,
    ));

    await preferences.setString('cart', '[]');
    await preferences.setString('name', name.trim());
    await preferences.setString('phone', phone.trim());

    return orderId;
  }

  // Демонстрационная оплата заказа.
  Future<void> payOrderDemo(String orderId) async {
    if (remote == null) {
      throw StateError('Firebase не подключён');
    }

    await remote!.payOrderDemo(orderId);
  }

  void setLanguage(String language) {
    if (!['ru', 'kk', 'en'].contains(language)) return;

    emit(state.copyWith(language: language));

    unawaited(
      preferences.setString('language', language),
    );
  }

  void setDark(bool dark) {
    emit(state.copyWith(dark: dark));

    unawaited(
      preferences.setBool('dark', dark),
    );
  }

  void saveProfile(String name, String phone) {
    emit(state.copyWith(
      name: name,
      phone: phone,
    ));

    unawaited(preferences.setString('name', name));
    unawaited(preferences.setString('phone', phone));

    if (remote != null) {
      unawaited(
        _syncRemote(
          () => remote!.saveProfile(
            name: name,
            phone: phone,
          ),
        ),
      );
    }
  }

  void clearUserData() {
    _loadGeneration++;

    emit(state.copyWith(
      favorites: const [],
      cart: const [],
      name: '',
      phone: '',
      clearSyncError: true,
    ));

    unawaited(preferences.remove('favorites'));
    unawaited(preferences.remove('cart'));
    unawaited(preferences.remove('name'));
    unawaited(preferences.remove('phone'));
  }
}
