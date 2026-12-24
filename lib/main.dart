
import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart' hide FirebaseService;
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_app_check/firebase_app_check.dart';

import 'firebase_options.dart';
import 'cubit/catalog_cubit.dart';
import 'cubit/shop_cubit.dart';
import 'cubit/auth_cubit.dart';
import 'repositories/product_repository.dart';
import 'screens/home.dart';
import 'screens/auth_screen.dart';
import 'services/api_service.dart';
import 'services/firebase_service.dart';

final navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  bool firebaseReady = false;

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    firebaseReady = true;

    // App Check для Web и Android.
    // Debug-провайдеры используются только при разработке.
    try {
      await FirebaseAppCheck.instance.activate(
  providerWeb: WebDebugProvider(),
  providerAndroid: const AndroidDebugProvider(),
);

      debugPrint('Firebase App Check activated');
    } catch (e) {
      debugPrint('App Check error: $e');
    }

    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      final route = message.data['route'];

      if (route == 'cart') {
        navigatorKey.currentState?.pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (_) => const HomeScreen(),
          ),
          (route) => false,
        );
      }
    });
  } catch (e) {
    debugPrint('Firebase error: $e');
  }

  final prefs = await SharedPreferences.getInstance();

  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );

  final FirebaseService? firebaseService =
      firebaseReady ? FirebaseService() : null;

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider<ShopCubit>(
          create: (_) => ShopCubit(
            prefs,
            remote: firebaseService,
          ),
        ),

        BlocProvider<CatalogCubit>(
          create: (_) => CatalogCubit(
            ProductRepository(ApiService(dio)),
          )..load(),
        ),

        if (firebaseService != null)
          BlocProvider<AuthCubit>(
            create: (_) => AuthCubit(firebaseService),
          ),
      ],
      child: TechShopApp(
        firebaseReady: firebaseReady,
      ),
    ),
  );
}

class TechShopApp extends StatelessWidget {
  final bool firebaseReady;

  const TechShopApp({
    super.key,
    this.firebaseReady = false,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ShopCubit, ShopState>(
      buildWhen: (a, b) =>
          a.language != b.language ||
          a.dark != b.dark,
      builder: (context, state) {
        return MaterialApp(
          title: 'TechShop',
          debugShowCheckedModeBanner: false,
          navigatorKey: navigatorKey,
          locale: Locale(state.language),
          supportedLocales: const [
            Locale('ru'),
            Locale('kk'),
            Locale('en'),
          ],
          localizationsDelegates:
              GlobalMaterialLocalizations.delegates,
          theme: _theme(Brightness.light),
          darkTheme: _theme(Brightness.dark),
          themeMode:
              state.dark ? ThemeMode.dark : ThemeMode.light,
          home: firebaseReady
              ? const _AuthGate()
              : const HomeScreen(),
        );
      },
    );
  }

  ThemeData _theme(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xff2563eb),
      brightness: brightness,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor:
          brightness == Brightness.light
              ? const Color(0xfff6f8fc)
              : null,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        elevation: 0,
        indicatorColor: scheme.primaryContainer,
        labelBehavior:
            NavigationDestinationLabelBehavior.alwaysShow,
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        final shop = context.read<ShopCubit>();

        if (state.status == AuthStatus.signedIn) {
          shop.clearUserData();
          shop.loadRemote();
        }

        if (state.status == AuthStatus.signedOut) {
          shop.clearUserData();
        }
      },
      child: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) {
          if (state.status == AuthStatus.signedIn) {
            return const HomeScreen();
          }

          return const AuthScreen();
        },
      ),
    );
  }
}
