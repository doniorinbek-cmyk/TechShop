
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'tech_ai_screen.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/catalog_cubit.dart';
import '../cubit/shop_cubit.dart';
import '../l10n/strings.dart';
import '../models/product.dart';
import '../repositories/product_repository.dart';
import '../services/firebase_service.dart';
import '../widgets/product_tile.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopCubit>().state;
    final lang = shop.language;
    final user = context.watch<AuthCubit>().state.user;
    final isAdmin = user?.uid == FirebaseService.adminUid;

    final pages = <Widget>[
      const CatalogScreen(),
      const FavoritesScreen(),
      const CartScreen(),
      const TechAIScreen(),
    ];

    if (isAdmin) {
      pages.add(const AdminOrdersScreen());
    }

    pages.add(const ProfileScreen());

    final profileIndex = isAdmin ? 5 : 4;

    if (index >= pages.length) {
      index = 0;
    }

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.bolt_rounded,
                color: Theme.of(context).colorScheme.onPrimary,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'TechShop',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                letterSpacing: -.8,
              ),
            ),
          ],
        ),
        centerTitle: false,
        actions: [
          IconButton(
            onPressed: () {
              setState(() => index = profileIndex);
            },
            icon: const Icon(Icons.account_circle_outlined),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: IndexedStack(
          index: index,
          children: pages,
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (v) {
          setState(() => index = v);
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.grid_view_outlined),
            selectedIcon: const Icon(Icons.grid_view_rounded),
            label: tr('catalog', lang),
          ),
          NavigationDestination(
            icon: const Icon(Icons.favorite_border),
            selectedIcon: const Icon(Icons.favorite),
            label: tr('favorites', lang),
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: shop.count > 0,
              label: Text('${shop.count}'),
              child: const Icon(Icons.shopping_bag_outlined),
            ),
            selectedIcon: const Icon(Icons.shopping_bag),
            label: tr('cart', lang),
          ),
          NavigationDestination(
            icon: const Icon(Icons.smart_toy_outlined),
            selectedIcon: const Icon(Icons.smart_toy),
            label: 'TechAI',
          ),
          if (isAdmin)
            NavigationDestination(
              icon: const Icon(Icons.admin_panel_settings_outlined),
              selectedIcon: const Icon(Icons.admin_panel_settings),
              label: tr('orders', lang),
            ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: tr('profile', lang),
          ),
        ],
      ),
    );
  }
}

class EmptyView extends StatelessWidget {
  final IconData icon;
  final String text;

  const EmptyView(this.icon, this.text, {super.key});

  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 48,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center),
          ],
        ),
      );
}

class ProductGrid extends StatelessWidget {
  final List<Product> items;
  final String prefix;

  const ProductGrid(this.items, this.prefix, {super.key});

  @override
  Widget build(BuildContext context) => GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
        gridDelegate:
            const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 260,
          mainAxisExtent: 252,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
        ),
        itemCount: items.length,
        itemBuilder: (_, i) => ProductTile(
          items[i],
          heroPrefix: prefix,
          key: ValueKey(items[i].id),
        ),
      );
}

class CatalogScreen extends StatelessWidget {
  const CatalogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<ShopCubit>().state.language;
    final scheme = Theme.of(context).colorScheme;

    return BlocBuilder<CatalogCubit, CatalogState>(
      builder: (context, state) {
        final cubit = context.read<CatalogCubit>();
        final categories = ProductRepository.categories.where(
          (c) => state.products.any((p) => p.category == c),
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
              child: Text(
                tr('catalog', lang),
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(
                      fontWeight: FontWeight.w900,
                      letterSpacing: -1,
                    ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                onChanged: cubit.search,
                decoration: InputDecoration(
                  hintText: tr('search', lang),
                  prefixIcon: const Icon(Icons.search_rounded),
                  fillColor: scheme.surface,
                ),
              ),
            ),
            SizedBox(
              height: 62,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  for (final cat in <String?>[null, ...categories])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(tr(cat ?? 'all', lang)),
                        selected: state.category == cat,
                        onSelected: (_) => cubit.category(cat),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${tr('products', lang)} · ${state.visible.length}',
                      style: TextStyle(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  PopupMenuButton<String>(
                    tooltip: tr('sort', lang),
                    onSelected: cubit.sort,
                    itemBuilder: (_) => ['default', 'low', 'high', 'rating']
                        .map(
                          (s) => PopupMenuItem(
                            value: s,
                            child: Text(tr(s, lang)),
                          ),
                        )
                        .toList(),
                    child: Row(
                      children: [
                        Icon(Icons.sort, color: scheme.primary),
                        const SizedBox(width: 5),
                        Text(tr('sort', lang)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: switch (state.status) {
                CatalogStatus.loading =>
                  const Center(child: CircularProgressIndicator()),
                CatalogStatus.failure => Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.cloud_off, size: 46),
                          const SizedBox(height: 10),
                          Text(
                            tr('error', lang),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          FilledButton.icon(
                            onPressed: cubit.load,
                            icon: const Icon(Icons.refresh),
                            label: Text(tr('retry', lang)),
                          ),
                        ],
                      ),
                    ),
                  ),
                CatalogStatus.ready => state.visible.isEmpty
                    ? EmptyView(
                        Icons.search_off,
                        tr('empty', lang),
                      )
                    : ProductGrid(state.visible, 'catalog'),
              },
            ),
          ],
        );
      },
    );
  }
}

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<ShopCubit>().state;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(18),
          child: Text(
            tr('favorites', s.language),
            style: Theme.of(context)
                .textTheme
                .headlineMedium
                ?.copyWith(fontWeight: FontWeight.w900),
          ),
        ),
        Expanded(
          child: s.favorites.isEmpty
              ? EmptyView(
                  Icons.favorite_border,
                  tr('emptyFavorites', s.language),
                )
              : ProductGrid(s.favorites, 'favorite'),
        ),
      ],
    );
  }
}

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  Future<void> _openCheckout(BuildContext context) async {
    final orderId = await showDialog<String>(
      context: context,
      builder: (_) => const _CheckoutDialog(),
    );

    if (!context.mounted || orderId == null) return;

    final paid = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _PaymentDialog(orderId: orderId),
    );

    if (!context.mounted) return;

    if (paid == true) {
      final lang = context.read<ShopCubit>().state.language;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${tr('orderCreated', lang)}: $orderId'),
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<ShopCubit>().state;
    final cubit = context.read<ShopCubit>();
    final lang = s.language;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(18),
          child: Text(
            tr('cart', lang),
            style: Theme.of(context)
                .textTheme
                .headlineMedium
                ?.copyWith(fontWeight: FontWeight.w900),
          ),
        ),
        Expanded(
          child: s.cart.isEmpty
              ? EmptyView(
                  Icons.shopping_bag_outlined,
                  tr('emptyCart', lang),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: s.cart.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = s.cart[index];

                    return Card(
                      elevation: 0,
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 80,
                              height: 90,
                              child: ProductImage(item.product),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.product.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    price(item.total),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      IconButton(
                                        tooltip: tr('remove', lang),
                                        onPressed: () =>
                                            cubit.setQuantity(
                                          item.product.id,
                                          item.quantity - 1,
                                        ),
                                        icon: const Icon(
                                          Icons.remove_circle_outline,
                                        ),
                                      ),
                                      Text('${item.quantity}'),
                                      IconButton(
                                        onPressed: () =>
                                            cubit.setQuantity(
                                          item.product.id,
                                          item.quantity + 1,
                                        ),
                                        icon: const Icon(
                                          Icons.add_circle_outline,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: tr('delete', lang),
                              onPressed: () => cubit.setQuantity(
                                item.product.id,
                                0,
                              ),
                              icon: const Icon(Icons.delete_outline),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
        if (s.cart.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
            child: Card(
              elevation: 0,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            tr('total', lang),
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Text(
                          price(s.total),
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w900),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => _openCheckout(context),
                        icon: const Icon(Icons.shopping_cart_checkout),
                        label: Text(tr('checkout', lang)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _CheckoutDialog extends StatefulWidget {
  const _CheckoutDialog();

  @override
  State<_CheckoutDialog> createState() => _CheckoutDialogState();
}

class _CheckoutDialogState extends State<_CheckoutDialog> {
  final formKey = GlobalKey<FormState>();
  late final TextEditingController nameController;
  late final TextEditingController phoneController;
  final addressController = TextEditingController();

  bool loading = false;
  String? error;

  @override
  void initState() {
    super.initState();
    final shop = context.read<ShopCubit>().state;
    nameController = TextEditingController(text: shop.name);
    phoneController = TextEditingController(text: shop.phone);
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!formKey.currentState!.validate()) return;

    setState(() {
      loading = true;
      error = null;
    });

    try {
      final orderId = await context.read<ShopCubit>().checkout(
            name: nameController.text.trim(),
            phone: phoneController.text.trim(),
            address: addressController.text.trim(),
          );

      if (!mounted) return;
      Navigator.of(context).pop(orderId);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        loading = false;
        error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<ShopCubit>().state.language;

    return AlertDialog(
      title: Text(tr('checkout', lang)),
      content: SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: tr('customerName', lang),
                  prefixIcon: const Icon(Icons.person_outline),
                ),
                validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? tr('enterName', lang)
                        : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: tr('phone', lang),
                  prefixIcon: const Icon(Icons.phone_outlined),
                ),
                validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? tr('enterPhone', lang)
                        : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: addressController,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: tr('address', lang),
                  prefixIcon: const Icon(Icons.location_on_outlined),
                ),
                validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? tr('enterAddress', lang)
                        : null,
              ),
              if (error != null) ...[
                const SizedBox(height: 12),
                Text(
                  error!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: loading
              ? null
              : () => Navigator.of(context).pop(),
          child: Text(tr('cancel', lang)),
        ),
        FilledButton(
          onPressed: loading ? null : submit,
          child: loading
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(tr('confirm', lang)),
        ),
      ],
    );
  }
}

class _PaymentDialog extends StatefulWidget {
  final String orderId;

  const _PaymentDialog({required this.orderId});

  @override
  State<_PaymentDialog> createState() => _PaymentDialogState();
}

class _PaymentDialogState extends State<_PaymentDialog> {
  bool loading = false;
  String? error;

  Future<void> pay() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      await context.read<ShopCubit>().payOrderDemo(widget.orderId);

      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        loading = false;
        error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<ShopCubit>().state.language;

    return PopScope(
      canPop: false,
      child: AlertDialog(
        icon: Icon(
          Icons.payment_rounded,
          size: 42,
          color: Theme.of(context).colorScheme.primary,
        ),
        title: Text(tr('demoPayment', lang)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              tr('orderCreated', lang),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            SelectableText(
              '${tr('order', lang)}: ${widget.orderId}',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              tr('demoPaymentInfo', lang),
              textAlign: TextAlign.center,
            ),
            if (error != null) ...[
              const SizedBox(height: 12),
              Text(
                error!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ],
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: loading ? null : pay,
              icon: loading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.lock_open_rounded),
              label: Text(
                loading
                    ? tr('processing', lang)
                    : tr('pay', lang),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final TextEditingController name;
  late final TextEditingController phone;

  @override
  void initState() {
    super.initState();
    final s = context.read<ShopCubit>().state;
    name = TextEditingController(text: s.name);
    phone = TextEditingController(text: s.phone);
  }

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ShopCubit>().state;
    final lang = state.language;
    final cubit = context.read<ShopCubit>();

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text(
          tr('profile', lang),
          style: Theme.of(context)
              .textTheme
              .headlineMedium
              ?.copyWith(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 16),
        Card(
          elevation: 0,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor:
                      Theme.of(context).colorScheme.primaryContainer,
                  child: const Icon(Icons.person_outline, size: 32),
                ),
                const SizedBox(height: 10),
                Text(
                  state.name.isEmpty
                      ? tr('guest', lang)
                      : state.name,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  tr('demo', lang),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: name,
                  decoration: InputDecoration(
                    labelText: tr('name', lang),
                    prefixIcon: const Icon(Icons.badge_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: phone,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: tr('phone', lang),
                    prefixIcon: const Icon(Icons.phone_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      cubit.saveProfile(
                        name.text.trim(),
                        phone.text.trim(),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(tr('saved', lang))),
                      );
                    },
                    child: Text(tr('save', lang)),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          tr('settings', lang),
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        Card(
          elevation: 0,
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.language),
                title: Text(tr('language', lang)),
                trailing: DropdownButton<String>(
                  value: lang,
                  onChanged: (v) {
                    if (v != null) cubit.setLanguage(v);
                  },
                  items: const [
                    DropdownMenuItem(
                      value: 'ru',
                      child: Text('Русский'),
                    ),
                    DropdownMenuItem(
                      value: 'kk',
                      child: Text('Қазақша'),
                    ),
                    DropdownMenuItem(
                      value: 'en',
                      child: Text('English'),
                    ),
                  ],
                ),
              ),
              SwitchListTile(
                secondary: const Icon(Icons.dark_mode_outlined),
                title: Text(tr('theme', lang)),
                value: state.dark,
                onChanged: cubit.setDark,
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.error,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          onPressed: () async {
            await context.read<AuthCubit>().signOut();

            if (!context.mounted) return;

            final authState = context.read<AuthCubit>().state;

            if (authState.status == AuthStatus.failure) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Ошибка выхода: ${authState.error}',
                  ),
                ),
              );
            }
          },
          icon: const Icon(Icons.logout),
          label: Text(tr('logout', lang)),
        ),
      ],
    );
  }
}

// ======================================================
// ADMIN ORDERS SCREEN
// ======================================================

class AdminOrdersScreen extends StatelessWidget {
  const AdminOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<AuthCubit>().state.user?.uid;
    final lang = context.watch<ShopCubit>().state.language;

    if (uid != FirebaseService.adminUid) {
      return EmptyView(
        Icons.lock_outline,
        tr('accessDenied', lang),
      );
    }

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseService().watchAllOrders(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                '${tr('loadOrdersError', lang)}:\n${snapshot.error}',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final orders = snapshot.data?.docs ?? [];

        String statusName(String status) {
          switch (status) {
            case 'new':
              return tr('new', lang);
            case 'processing':
              return tr('inProgress', lang);
            case 'shipped':
              return tr('shipped', lang);
            case 'delivered':
              return tr('delivered', lang);
            case 'cancelled':
              return tr('cancelled', lang);
            default:
              return status;
          }
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
              child: Text(
                tr('manageOrders', lang),
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(fontWeight: FontWeight.w900),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Text(
                '${tr('allOrders', lang)}: ${orders.length}',
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: orders.isEmpty
                  ? EmptyView(
                      Icons.inventory_2_outlined,
                      tr('noOrders', lang),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: orders.length,
                      itemBuilder: (context, index) {
                        final doc = orders[index];
                        final data = doc.data();

                        final status =
                            data['status'] as String? ?? 'new';
                        final items =
                            data['items'] as List<dynamic>? ?? [];
                        final total =
                            (data['total'] as num?)?.toDouble() ?? 0;
                        final paymentStatus =
                            data['paymentStatus'] ?? 'not_paid';

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          elevation: 0,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${tr('order', lang)} № ${doc.id}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  '${tr('customer', lang)}: ${data['customerName'] ?? '—'}',
                                ),
                                Text(
                                  '${tr('phone', lang)}: ${data['customerPhone'] ?? '—'}',
                                ),
                                Text(
                                  '${tr('email', lang)}: ${data['email'] ?? '—'}',
                                ),
                                Text(
                                  '${tr('address', lang)}: ${data['deliveryAddress'] ?? '—'}',
                                ),
                                const Divider(height: 24),
                                Text(
                                  '${tr('items', lang)}:',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                for (final item in items)
                                  if (item is Map)
                                    Padding(
                                      padding:
                                          const EdgeInsets.only(top: 5),
                                      child: Text(
                                        '${item['title'] ?? 'Товар'} × ${item['quantity'] ?? 1}',
                                      ),
                                    ),
                                const Divider(height: 24),
                                Text(
                                  '${tr('total', lang)}: ${price(total)}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 17,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${tr('payment', lang)}: ${paymentStatus == 'paid' ? tr('paid', lang) : tr('notPaid', lang)}',
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  '${tr('orderStatus', lang)}:',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                DropdownButtonFormField<String>(
                                  initialValue: status,
                                  isExpanded: true,
                                  decoration: const InputDecoration(
                                    border: OutlineInputBorder(),
                                  ),
                                  items: [
                                    'new',
                                    'processing',
                                    'shipped',
                                    'delivered',
                                    'cancelled',
                                  ].map((value) {
                                    return DropdownMenuItem<String>(
                                      value: value,
                                      child: Text(statusName(value)),
                                    );
                                  }).toList(),
                                  onChanged: (newStatus) async {
                                    if (newStatus == null ||
                                        newStatus == status) {
                                      return;
                                    }

                                    try {
                                      await FirebaseService()
                                          .updateOrderStatus(
                                        orderId: doc.id,
                                        status: newStatus,
                                      );

                                      if (!context.mounted) return;

                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            '${tr('orderStatus', lang)}: ${statusName(newStatus)}',
                                          ),
                                        ),
                                      );
                                    } catch (e) {
                                      if (!context.mounted) return;

                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text('Error: $e'),
                                        ),
                                      );
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}
