import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'cubit/catalog_cubit.dart';
import 'cubit/shop_cubit.dart';
import 'repositories/product_repository.dart';
import 'screens/home.dart';
import 'services/api_service.dart';
import 'services/firebase_service.dart';
import 'cubit/auth_cubit.dart';
import 'screens/auth_screen.dart';

final navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var firebaseReady = false;
  try {
    await Firebase.initializeApp();
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      final route = message.data['route'];
      if (route == 'cart') navigatorKey.currentState?.pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const HomeScreen()), (r) => false);
    });
    firebaseReady = true;
  } catch (_) {
    // The app remains usable in local/demo mode until google-services.json is added.
  }
  final prefs = await SharedPreferences.getInstance();
  final dio = Dio(BaseOptions(connectTimeout: const Duration(seconds:10),
      receiveTimeout: const Duration(seconds:15)));
  final firebaseService = firebaseReady ? FirebaseService() : null;
  final providers = <BlocProvider>[ 
    BlocProvider(create: (_) => ShopCubit(prefs, remote: firebaseService)),
    BlocProvider(create: (_) => CatalogCubit(ProductRepository(ApiService(dio)))..load()),
    if (firebaseReady) BlocProvider(create: (_) => AuthCubit(FirebaseService())),
  ];
  runApp(MultiBlocProvider(providers: providers, child: TechShopApp(firebaseReady: firebaseReady)));
}
class TechShopApp extends StatelessWidget {
  final bool firebaseReady;
  const TechShopApp({super.key, this.firebaseReady = false});
  @override
  Widget build(BuildContext context) => BlocBuilder<ShopCubit,ShopState>(
    buildWhen: (a,b) => a.language != b.language || a.dark != b.dark,
    builder: (context,state) => MaterialApp(
      title:'TechShop', debugShowCheckedModeBanner:false,
      navigatorKey: navigatorKey,
      locale: Locale(state.language),
      supportedLocales: const [Locale('ru'),Locale('kk'),Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: _theme(Brightness.light), darkTheme:_theme(Brightness.dark),
      themeMode: state.dark ? ThemeMode.dark : ThemeMode.light,
      home: firebaseReady ? const _AuthGate() : const HomeScreen(),
    ),
  );
  ThemeData _theme(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(seedColor: const Color(0xff2563eb), brightness: brightness);
    return ThemeData(useMaterial3:true, colorScheme:scheme,
      scaffoldBackgroundColor: brightness==Brightness.light?const Color(0xfff6f8fc):null,
      inputDecorationTheme: InputDecorationTheme(
        filled:true, border:OutlineInputBorder(borderRadius:BorderRadius.circular(18),borderSide:BorderSide.none),
      ),
      navigationBarTheme: NavigationBarThemeData(
        elevation:0, indicatorColor:scheme.primaryContainer,
        labelBehavior:NavigationDestinationLabelBehavior.alwaysShow),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();
  @override Widget build(BuildContext context) => BlocListener<AuthCubit, AuthState>(listener: (context, state) { if (state.status == AuthStatus.signedIn) context.read<ShopCubit>().loadRemote(); if (state.status == AuthStatus.signedOut) context.read<ShopCubit>().clearUserData(); }, child: BlocBuilder<AuthCubit, AuthState>(builder: (_, state) => state.status == AuthStatus.signedIn ? const HomeScreen() : const AuthScreen()));
}
