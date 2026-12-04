// Fichier : lib/main.dart
import 'package:flutter/material.dart';
import 'screens/cart_screen.dart';
import 'screens/catalog_screen.dart';
import 'screens/product_detail_screen.dart';

void main() => runApp(const TechStoreApp());

class TechStoreApp extends StatelessWidget {
  const TechStoreApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TechStore Flutter',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      initialRoute: CatalogScreen.routeName,
      routes: {
        CatalogScreen.routeName: (context) => const CatalogScreen(),
        ProductDetailScreen.routeName: (context) => const ProductDetailScreen(),
        CartScreen.routeName: (context) => const CartScreen(),
      },
    );
  }
}
