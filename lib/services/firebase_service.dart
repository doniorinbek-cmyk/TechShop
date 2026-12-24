
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import '../models/product.dart';

class FirebaseService {
  final FirebaseAuth auth;
  final FirebaseFirestore db;
  final FirebaseMessaging messaging;

  // UID администратора TechShop.
  static const String adminUid =
      'f5XsVWTE1TQvea6us34Rkib3ocF2';

  FirebaseService({
    FirebaseAuth? auth,
    FirebaseFirestore? db,
    FirebaseMessaging? messaging,
  })  : auth = auth ?? FirebaseAuth.instance,
        db = db ?? FirebaseFirestore.instance,
        messaging = messaging ?? FirebaseMessaging.instance;

  Stream<User?> get userChanges => auth.userChanges();

  String? get currentUserId => auth.currentUser?.uid;

  bool get isAdmin => currentUserId == adminUid;

  CollectionReference<Map<String, dynamic>> get _orders =>
      db.collection('orders');

  Future<UserCredential> signIn(
    String email,
    String password,
  ) {
    return auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<UserCredential> register(
    String email,
    String password, {
    required String name,
    required String phone,
  }) async {
    final result = await auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    try {
      await saveProfile(name: name, phone: phone);
    } catch (_) {
      try {
        await result.user?.delete();
      } catch (_) {
        await auth.signOut();
      }
      rethrow;
    }

    return result;
  }

  Future<void> signOut() => auth.signOut();

  CollectionReference<Map<String, dynamic>> _collection(
    String uid,
    String name,
  ) {
    return db.collection('users').doc(uid).collection(name);
  }

  Map<String, dynamic> _product(Product product) {
    return {
      'title': product.title,
      'price': product.price,
      'image': product.thumbnail,
      'description': product.description,
      'category': product.category,
      'rating': product.rating,
    };
  }

  Product _readProduct(
    String id,
    Map<String, dynamic> data,
  ) {
    return Product.fromJson({
      'id': int.tryParse(id) ?? 0,
      'title': data['title'] ?? '',
      'price': data['price'] ?? 0,
      'thumbnail': data['image'] ?? '',
      'description': data['description'] ?? '',
      'category': data['category'] ?? '',
      'rating': data['rating'] ?? 0,
    });
  }

  Future<void> saveProfile({
    required String name,
    required String phone,
    String? token,
  }) async {
    final user = auth.currentUser;

    if (user == null) {
      throw StateError('Пользователь не авторизован');
    }

    final ref = db.collection('users').doc(user.uid);

    await db.runTransaction((transaction) async {
      final snapshot = await transaction.get(ref);

      final data = <String, dynamic>{
        'name': name.trim(),
        'phone': phone.trim(),
        if (token != null) 'fcmToken': token,
      };

      if (!snapshot.exists) {
        data['email'] = user.email ?? '';
        data['createdAt'] = FieldValue.serverTimestamp();
      }

      transaction.set(
        ref,
        data,
        SetOptions(merge: true),
      );
    });
  }

  Future<void> setFavorite(
    Product product,
    bool enabled,
  ) async {
    final user = auth.currentUser;

    if (user == null) {
      throw StateError(
        'Нельзя сохранить избранное: пользователь не авторизован',
      );
    }

    final ref = _collection(
      user.uid,
      'favorites',
    ).doc('${product.id}');

    if (enabled) {
      await ref.set(_product(product));
    } else {
      await ref.delete();
    }
  }

  Future<void> setCart(CartItem item) async {
    final user = auth.currentUser;

    if (user == null) {
      throw StateError(
        'Нельзя сохранить корзину: пользователь не авторизован',
      );
    }

    if (item.quantity <= 0) {
      throw ArgumentError(
        'Количество товара должно быть больше нуля',
      );
    }

    final ref = _collection(
      user.uid,
      'cart',
    ).doc('${item.product.id}');

    await ref.set({
      ..._product(item.product),
      'quantity': item.quantity,
    });
  }

  Future<void> removeCart(int id) async {
    final user = auth.currentUser;

    if (user == null) {
      throw StateError(
        'Нельзя удалить товар: пользователь не авторизован',
      );
    }

    await _collection(
      user.uid,
      'cart',
    ).doc('$id').delete();
  }

  Future<List<Product>> loadFavorites() async {
    final user = auth.currentUser;

    if (user == null) return [];

    final snapshot = await _collection(
      user.uid,
      'favorites',
    ).get();

    return snapshot.docs.map((doc) {
      return _readProduct(doc.id, doc.data());
    }).toList();
  }

  Future<List<CartItem>> loadCart() async {
    final user = auth.currentUser;

    if (user == null) return [];

    final snapshot = await _collection(
      user.uid,
      'cart',
    ).get();

    return snapshot.docs.map((doc) {
      final data = doc.data();

      final product = _readProduct(
        doc.id,
        data,
      );

      final quantity =
          (data['quantity'] as num?)?.toInt() ?? 1;

      return CartItem(
        product,
        quantity > 0 ? quantity : 1,
      );
    }).toList();
  }

  Future<Map<String, String>> loadProfile() async {
    final user = auth.currentUser;

    if (user == null) return {};

    final snapshot = await db
        .collection('users')
        .doc(user.uid)
        .get();

    final data = snapshot.data() ?? {};

    return {
      'name': data['name'] as String? ?? '',
      'phone': data['phone'] as String? ?? '',
    };
  }

  // Создание заказа в общей коллекции orders.
  Future<String> createOrder({
    required List<CartItem> items,
    required String name,
    required String phone,
    required String address,
  }) async {
    final user = auth.currentUser;

    if (user == null) {
      throw StateError(
        'Для оформления заказа необходимо войти в аккаунт',
      );
    }

    if (items.isEmpty) {
      throw ArgumentError('Корзина пуста');
    }

    if (name.trim().isEmpty ||
        phone.trim().isEmpty ||
        address.trim().isEmpty) {
      throw ArgumentError(
        'Заполните имя, телефон и адрес доставки',
      );
    }

    for (final item in items) {
      if (item.quantity <= 0 || item.product.price < 0) {
        throw ArgumentError('Некорректные данные товара');
      }
    }

    final total = items.fold<double>(
      0,
      (sum, item) => sum + item.total,
    );

    final orderRef = _orders.doc();

    final cartCollection = _collection(
      user.uid,
      'cart',
    );

    final batch = db.batch();

    batch.set(orderRef, {
      'userId': user.uid,
      'customerName': name.trim(),
      'customerPhone': phone.trim(),
      'deliveryAddress': address.trim(),
      'email': user.email ?? '',
      'items': items.map((item) {
        return {
          'productId': item.product.id,
          'title': item.product.title,
          'price': item.product.price,
          'image': item.product.thumbnail,
          'category': item.product.category,
          'quantity': item.quantity,
          'total': item.total,
        };
      }).toList(),
      'total': total,
      'status': 'new',
      'paymentStatus': 'not_paid',
      'createdAt': FieldValue.serverTimestamp(),
    });

    for (final item in items) {
      batch.delete(
        cartCollection.doc('${item.product.id}'),
      );
    }

    await batch.commit();

    return orderRef.id;
  }

  // Заказы текущего покупателя.
  Stream<QuerySnapshot<Map<String, dynamic>>> watchMyOrders() {
    final user = auth.currentUser;

    if (user == null) {
      throw StateError('Пользователь не авторизован');
    }

    return _orders
        .where('userId', isEqualTo: user.uid)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // Все заказы для административного экрана.
  Stream<QuerySnapshot<Map<String, dynamic>>> watchAllOrders() {
    if (!isAdmin) {
      throw StateError(
        'Доступ запрещён: только администратор может просматривать все заказы',
      );
    }

    return _orders
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // Изменение статуса заказа администратором.
  Future<void> updateOrderStatus({
    required String orderId,
    required String status,
  }) async {
    if (!isAdmin) {
      throw StateError(
        'Изменять статусы заказов может только администратор',
      );
    }

    const allowedStatuses = [
      'new',
      'processing',
      'shipped',
      'delivered',
      'cancelled',
    ];

    if (!allowedStatuses.contains(status)) {
      throw ArgumentError('Недопустимый статус заказа');
    }

    if (orderId.trim().isEmpty) {
      throw ArgumentError('Неверный номер заказа');
    }

    final orderRef = _orders.doc(orderId);

    await orderRef.update({
      'status': status,
    });
  }

  // Демонстрационная оплата заказа.
  // Реальные деньги не списываются.
  Future<void> payOrderDemo(String orderId) async {
    final user = auth.currentUser;

    if (user == null) {
      throw StateError('Пользователь не авторизован');
    }

    if (orderId.trim().isEmpty) {
      throw ArgumentError('Неверный номер заказа');
    }

    final orderRef = _orders.doc(orderId);

    await db.runTransaction((transaction) async {
      final snapshot = await transaction.get(orderRef);

      if (!snapshot.exists) {
        throw StateError('Заказ не найден');
      }

      final data = snapshot.data()!;

      if (data['userId'] != user.uid) {
        throw StateError('Заказ не принадлежит этому пользователю');
      }

      if (data['paymentStatus'] != 'not_paid') {
        throw StateError('Этот заказ уже оплачен');
      }

      transaction.update(orderRef, {
        'paymentStatus': 'paid',
        'paidAt': FieldValue.serverTimestamp(),
      });
    });
  }

  Future<String?> registerMessaging() async {
    await messaging.requestPermission();

    final token = await messaging.getToken();
    final user = auth.currentUser;

    if (token != null && user != null) {
      final ref = db.collection('users').doc(user.uid);

      await db.runTransaction((transaction) async {
        final snapshot = await transaction.get(ref);

        if (snapshot.exists) {
          transaction.update(
            ref,
            {'fcmToken': token},
          );
        }
      });
    }

    return token;
  }
}

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(
  RemoteMessage message,
) async {}
