import 'package:flutter/material.dart';

import 'screens/cart_screen.dart';
import 'screens/checkout_screen.dart';
import 'screens/main_navigation_screen.dart';
import 'screens/not_found_screen.dart';
import 'screens/order_history_screen.dart';
import 'screens/product_detail_screen.dart';
import 'models/product.dart';
import 'services/store_service.dart';

void main() => runApp(TechStoreApp(storeService: StoreService()));

class TechStoreApp extends StatelessWidget {
  const TechStoreApp({super.key, required this.storeService});

  final StoreService storeService;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TechStore Flutter',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      initialRoute: MainNavigationScreen.routeName,
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case MainNavigationScreen.routeName:
            return MaterialPageRoute<void>(
              settings: settings,
              builder: (_) => MainNavigationScreen(storeService: storeService),
            );
          case ProductDetailScreen.routeName:
            final argument = settings.arguments;
            if (argument is Product) {
              return MaterialPageRoute<void>(
                settings: settings,
                builder: (_) => const ProductDetailScreen(),
              );
            }
            return _notFoundRoute(settings, 'Produit invalide ou manquant.');
          case CartScreen.routeName:
            final argument = settings.arguments;
            if (argument is StoreService) {
              return MaterialPageRoute<void>(
                settings: settings,
                builder: (_) => CartScreen(storeService: argument),
              );
            }
            return _notFoundRoute(settings, 'Panier invalide ou inaccessible.');
          case CheckoutScreen.routeName:
            final argument = settings.arguments;
            if (argument is StoreService) {
              return MaterialPageRoute<bool>(
                settings: settings,
                builder: (_) => CheckoutScreen(storeService: argument),
              );
            }
            return _notFoundRoute(
              settings,
              'Données de livraison invalides ou manquantes.',
            );
          case OrderHistoryScreen.routeName:
            final argument = settings.arguments;
            if (argument is StoreService) {
              return MaterialPageRoute<void>(
                settings: settings,
                builder: (_) => OrderHistoryScreen(storeService: argument),
              );
            }
            return _notFoundRoute(
              settings,
              'Historique des commandes indisponible.',
            );
          default:
            return _notFoundRoute(
              settings,
              'La page demandée (${settings.name ?? 'inconnue'}) n’existe pas.',
            );
        }
      },
    );
  }
}

MaterialPageRoute<void> _notFoundRoute(RouteSettings settings, String message) {
  return MaterialPageRoute<void>(
    settings: settings,
    builder: (_) => NotFoundScreen(message: message),
  );
}
