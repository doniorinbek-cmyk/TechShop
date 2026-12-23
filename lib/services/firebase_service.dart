import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../models/product.dart';

class FirebaseService {
  final FirebaseAuth auth;
  final FirebaseFirestore db;
  final FirebaseMessaging messaging;
  FirebaseService({FirebaseAuth? auth, FirebaseFirestore? db, FirebaseMessaging? messaging})
      : auth = auth ?? FirebaseAuth.instance,
        db = db ?? FirebaseFirestore.instance,
        messaging = messaging ?? FirebaseMessaging.instance;

  Stream<User?> get userChanges => auth.userChanges();
  Future<UserCredential> signIn(String email, String password) => auth.signInWithEmailAndPassword(email: email, password: password);
  Future<UserCredential> register(String email, String password) => auth.createUserWithEmailAndPassword(email: email, password: password);
  Future<void> signOut() => auth.signOut();

  CollectionReference<Map<String, dynamic>> _collection(String uid, String name) => db.collection('users').doc(uid).collection(name);
  Map<String, dynamic> _product(Product p) => {'title': p.title, 'price': p.price, 'image': p.thumbnail, 'description': p.description, 'category': p.category, 'rating': p.rating};

  Future<void> saveProfile({required String name, required String phone, String? token}) async {
    final user = auth.currentUser; if (user == null) return;
    await db.collection('users').doc(user.uid).set({'name': name, 'phone': phone, 'email': user.email, if (token != null) 'fcmToken': token, 'updatedAt': FieldValue.serverTimestamp()}, SetOptions(merge: true));
  }
  Future<void> setFavorite(Product p, bool enabled) async {
    final user = auth.currentUser; if (user == null) return;
    final ref = _collection(user.uid, 'favorites').doc('${p.id}');
    if (enabled) { await ref.set(_product(p)); } else { await ref.delete(); }
  }
  Future<void> setCart(CartItem item) async {
    final user = auth.currentUser; if (user == null) return;
    await _collection(user.uid, 'cart').doc('${item.product.id}').set({..._product(item.product), 'quantity': item.quantity});
  }
  Future<void> removeCart(int id) async { final user = auth.currentUser; if (user != null) await _collection(user.uid, 'cart').doc('$id').delete(); }
  Future<List<Product>> loadFavorites() async { final user = auth.currentUser; if (user == null) return []; final snap = await _collection(user.uid, 'favorites').get(); return snap.docs.map((d) => Product.fromJson({'id': int.tryParse(d.id) ?? 0, ...d.data(), 'thumbnail': d.data()['image'] ?? ''})).toList(); }
  Future<List<CartItem>> loadCart() async { final user = auth.currentUser; if (user == null) return []; final snap = await _collection(user.uid, 'cart').get(); return snap.docs.map((d) { final data = d.data(); return CartItem(Product.fromJson({'id': int.tryParse(d.id) ?? 0, ...data, 'thumbnail': data['image'] ?? ''}), (data['quantity'] as num?)?.toInt() ?? 1); }).toList(); }
  Future<Map<String, String>> loadProfile() async { final user = auth.currentUser; if (user == null) return {}; final snap = await db.collection('users').doc(user.uid).get(); final data = snap.data() ?? {}; return {'name': data['name'] as String? ?? '', 'phone': data['phone'] as String? ?? ''}; }
  Future<String?> registerMessaging() async {
    await messaging.requestPermission();
    final token = await messaging.getToken();
    if (token != null) await saveProfile(name: '', phone: '', token: token);
    return token;
  }
}

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Firebase is initialized by the application entry point in production builds.
}
