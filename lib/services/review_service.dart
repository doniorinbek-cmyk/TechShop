
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ReviewService {
  final FirebaseFirestore db;
  final FirebaseAuth auth;

  ReviewService({
    FirebaseFirestore? db,
    FirebaseAuth? auth,
  })  : db = db ?? FirebaseFirestore.instance,
        auth = auth ?? FirebaseAuth.instance;

  String? get currentUserId => auth.currentUser?.uid;

  CollectionReference<Map<String, dynamic>> _reviews(
    int productId,
  ) {
    return db
        .collection('reviews')
        .doc(productId.toString())
        .collection('items');
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchReviews(
    int productId,
  ) {
    return _reviews(productId)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Future<void> addReview({
    required int productId,
    required String userName,
    required double rating,
    required String comment,
  }) async {
    final user = auth.currentUser;

    if (user == null) {
      throw StateError('Войдите в аккаунт, чтобы оставить отзыв');
    }

    if (rating < 1 || rating > 5) {
      throw ArgumentError('Оценка должна быть от 1 до 5');
    }

    if (comment.trim().isEmpty) {
      throw ArgumentError('Напишите текст отзыва');
    }

    final reviewRef = _reviews(productId).doc(user.uid);

    if ((await reviewRef.get()).exists) {
      throw StateError('Вы уже оставили отзыв на этот товар');
    }

    await reviewRef.set({
      'userId': user.uid,
      'userName': userName.trim().isEmpty
          ? (user.displayName ?? 'Покупатель')
          : userName.trim(),
      'rating': rating,
      'comment': comment.trim(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateReview({
    required int productId,
    required double rating,
    required String comment,
    required String userName,
  }) async {
    final user = auth.currentUser;

    if (user == null) {
      throw StateError('Необходимо войти в аккаунт');
    }

    if (rating < 1 || rating > 5) {
      throw ArgumentError('Оценка должна быть от 1 до 5');
    }

    if (comment.trim().isEmpty) {
      throw ArgumentError('Напишите текст отзыва');
    }

    await _reviews(productId).doc(user.uid).update({
      'userName': userName.trim().isEmpty
          ? (user.displayName ?? 'Покупатель')
          : userName.trim(),
      'rating': rating,
      'comment': comment.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteReview(int productId) async {
    final user = auth.currentUser;

    if (user == null) {
      throw StateError('Необходимо войти в аккаунт');
    }

    await _reviews(productId).doc(user.uid).delete();
  }
}
