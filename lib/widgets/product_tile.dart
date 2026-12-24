
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/product.dart';
import '../cubit/shop_cubit.dart';
import '../l10n/strings.dart';
import '../services/review_service.dart';

String price(double value) => '\$${value.toStringAsFixed(2)}';

class ProductImage extends StatelessWidget {
  final Product product;

  const ProductImage(this.product, {super.key});

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(18),
        ),
        padding: const EdgeInsets.all(10),
        child: product.thumbnail.isEmpty
            ? const Center(
                child: Icon(Icons.devices_other_rounded, size: 58),
              )
            : Image.network(
                product.thumbnail,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Center(
                  child: Icon(Icons.devices_other_rounded, size: 58),
                ),
                loadingBuilder: (context, child, event) =>
                    event == null
                        ? child
                        : const Center(
                            child: SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            ),
                          ),
              ),
      );
}

void addToCart(BuildContext context, Product product) {
  final shop = context.read<ShopCubit>();
  shop.add(product);

  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(tr('added', shop.state.language)),
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 1),
    ),
  );
}

class ProductTile extends StatelessWidget {
  final Product product;
  final String heroPrefix;

  const ProductTile(
    this.product, {
    required this.heroPrefix,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ShopCubit>().state;
    final scheme = Theme.of(context).colorScheme;
    final heroTag = '${heroPrefix}_${product.id}';

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
      ),
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ProductDetails(
              product,
              heroTag: heroTag,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Hero(
                        tag: heroTag,
                        child: ProductImage(product),
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: Material(
                        color: scheme.surface,
                        shape: const CircleBorder(),
                        child: IconButton(
                          icon: Icon(
                            state.isFavorite(product.id)
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: state.isFavorite(product.id)
                                ? Colors.redAccent
                                : null,
                          ),
                          onPressed: () => context
                              .read<ShopCubit>()
                              .toggleFavorite(product),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                tr(product.category, state.language),
                style: TextStyle(
                  color: scheme.primary,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                product.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(
                    Icons.star_rounded,
                    color: Colors.amber,
                    size: 16,
                  ),
                  Text(
                    product.rating.toStringAsFixed(1),
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      price(product.price),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  IconButton.filled(
                    onPressed: () => addToCart(context, product),
                    icon: const Icon(
                      Icons.add_shopping_cart,
                      size: 19,
                    ),
                    tooltip: tr('add', state.language),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProductDetails extends StatelessWidget {
  final Product product;
  final String heroTag;

  const ProductDetails(
    this.product, {
    required this.heroTag,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ShopCubit>().state;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('TechShop'),
        actions: [
          IconButton(
            onPressed: () =>
                context.read<ShopCubit>().toggleFavorite(product),
            icon: Icon(
              state.isFavorite(product.id)
                  ? Icons.favorite
                  : Icons.favorite_border,
              color: state.isFavorite(product.id)
                  ? Colors.redAccent
                  : null,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SizedBox(
            height: 300,
            child: Hero(
              tag: heroTag,
              child: ProductImage(product),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            tr(product.category, state.language),
            style: TextStyle(
              color: scheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            product.title,
            style: Theme.of(context)
                .textTheme
                .headlineMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.star_rounded, color: Colors.amber),
              Text(product.rating.toStringAsFixed(1)),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            tr('description', state.language),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            product.description,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 30),
          const Divider(),
          const SizedBox(height: 12),
          ReviewSection(product: product),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  price(product.price),
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              FilledButton.icon(
                onPressed: () => addToCart(context, product),
                icon: const Icon(Icons.shopping_bag_outlined),
                label: Text(tr('add', state.language)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ReviewSection extends StatefulWidget {
  final Product product;

  const ReviewSection({
    required this.product,
    super.key,
  });

  @override
  State<ReviewSection> createState() => _ReviewSectionState();
}

class _ReviewSectionState extends State<ReviewSection> {
  final ReviewService _service = ReviewService();

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  Future<void> _openEditor({
    Map<String, dynamic>? existing,
  }) async {
    if (_service.currentUserId == null) {
      _message('Войдите в аккаунт, чтобы оставить отзыв.');
      return;
    }

    final commentController = TextEditingController(
      text: existing?['comment'] as String? ?? '',
    );

    double rating = (existing?['rating'] as num?)?.toDouble() ?? 5;

    final shopState = context.read<ShopCubit>().state;
    final userName = shopState.name;

    try {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: Text(
                existing == null
                    ? 'Оставить отзыв'
                    : 'Редактировать отзыв',
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Ваша оценка'),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        final value = index + 1;

                        return IconButton(
                          onPressed: () {
                            setDialogState(() {
                              rating = value.toDouble();
                            });
                          },
                          icon: Icon(
                            value <= rating
                                ? Icons.star_rounded
                                : Icons.star_border_rounded,
                            color: Colors.amber,
                            size: 30,
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: commentController,
                      maxLines: 4,
                      maxLength: 1000,
                      decoration: const InputDecoration(
                        labelText: 'Комментарий',
                        hintText: 'Расскажите о товаре...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () =>
                      Navigator.pop(dialogContext),
                  child: const Text('Отмена'),
                ),
                FilledButton(
                  onPressed: () async {
                    final comment =
                        commentController.text.trim();

                    if (comment.isEmpty) {
                      _message('Напишите текст отзыва.');
                      return;
                    }

                    try {
                      if (existing == null) {
                        await _service.addReview(
                          productId: widget.product.id,
                          userName: userName,
                          rating: rating,
                          comment: comment,
                        );
                      } else {
                        await _service.updateReview(
                          productId: widget.product.id,
                          userName: userName,
                          rating: rating,
                          comment: comment,
                        );
                      }

                      if (!mounted) return;

                      Navigator.pop(dialogContext);
                      _message(
                        existing == null
                            ? 'Отзыв добавлен.'
                            : 'Отзыв обновлён.',
                      );
                    } catch (e) {
                      _message('Ошибка: $e');
                    }
                  },
                  child: const Text('Сохранить'),
                ),
              ],
            );
          },
        ),
      );
    } finally {
      commentController.dispose();
    }
  }

  Future<void> _deleteReview() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Удалить отзыв?'),
        content: const Text(
          'Вы действительно хотите удалить свой отзыв?',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(dialogContext, true),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await _service.deleteReview(widget.product.id);
      _message('Отзыв удалён.');
    } catch (e) {
      _message('Ошибка удаления: $e');
    }
  }

  String _formatDate(dynamic value) {
    if (value is! Timestamp) return 'Недавно';

    final date = value.toDate();

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year;

    return '$day.$month.$year';
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = _service.currentUserId;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Отзывы покупателей',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (currentUserId != null)
              FilledButton.tonalIcon(
                onPressed: () => _openEditor(),
                icon: const Icon(Icons.rate_review_outlined),
                label: const Text('Написать'),
              ),
          ],
        ),
        const SizedBox(height: 16),
        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: _service.watchReviews(widget.product.id),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Text(
                'Не удалось загрузить отзывы.',
              );
            }

            if (snapshot.connectionState ==
                ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            final reviews = snapshot.data?.docs ?? [];

            if (reviews.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: Text(
                    'Пока нет отзывов. Будьте первым!',
                  ),
                ),
              );
            }

            final ownReview = reviews.where(
              (review) => review.id == currentUserId,
            );

            return Column(
              children: [
                ...reviews.map((document) {
                  final data = document.data();
                  final isMine =
                      document.id == currentUserId;

                  final rating =
                      (data['rating'] as num?)?.toDouble() ?? 0;

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const CircleAvatar(
                                child: Icon(Icons.person_outline),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      data['userName'] as String? ??
                                          'Покупатель',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      _formatDate(data['createdAt']),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              if (isMine)
                                PopupMenuButton<String>(
                                  onSelected: (value) {
                                    if (value == 'edit') {
                                      _openEditor(existing: data);
                                    } else if (value == 'delete') {
                                      _deleteReview();
                                    }
                                  },
                                  itemBuilder: (_) => const [
                                    PopupMenuItem(
                                      value: 'edit',
                                      child: Text('Редактировать'),
                                    ),
                                    PopupMenuItem(
                                      value: 'delete',
                                      child: Text('Удалить'),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: List.generate(5, (index) {
                              return Icon(
                                index < rating
                                    ? Icons.star_rounded
                                    : Icons.star_border_rounded,
                                color: Colors.amber,
                                size: 20,
                              );
                            }),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            data['comment'] as String? ?? '',
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                if (currentUserId != null && ownReview.isEmpty)
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _openEditor(),
                      icon: const Icon(Icons.add_comment_outlined),
                      label: const Text('Оставить отзыв'),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
