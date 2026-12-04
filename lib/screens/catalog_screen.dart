// Fichier : lib/screens/catalog_screen.dart
import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/store_service.dart';
import '../widgets/product_card.dart';
import 'cart_screen.dart';
import 'product_detail_screen.dart';
import '../widgets/category_filter_bar.dart';

class CatalogScreen extends StatefulWidget {
  static const String routeName = '/';
  const CatalogScreen({super.key});
  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final StoreService _storeService = StoreService();
  void _addProduct(Product product) {
    setState(() => _storeService.addToCart(product));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.name} ajouté au panier'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';
  String _selectedCategory = 'Tout';

  final List<String> _categories = [
    'Tout',
    'Audio',
    'Accessoires',
    'Bureautique',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openProductDetail(Product product) async {
    final result = await Navigator.pushNamed(
      context,
      ProductDetailScreen.routeName,
      arguments: product,
    );
    if (result == true) _addProduct(product);
  }

  Future<void> _openCart() async {
    final result = await Navigator.pushNamed(
      context,
      CartScreen.routeName,
      arguments: _storeService,
    );
    setState(() {});
    if (result == 'order_confirmed' && mounted) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Commande validée'),
          content: const Text(
            'Merci pour votre achat ! Votre panier a été réinitialisé.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
  final products = _storeService.filterProducts(
    query: _searchQuery,
    category: _selectedCategory,
  );    
  return Scaffold(
      appBar: AppBar(
        title: const Text('TechStore Flutter'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _openCart,
            icon: Badge(
              label: Text('${_storeService.cartCount}'),
              isLabelVisible: _storeService.cartCount > 0,
              child: const Icon(Icons.shopping_cart),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
  children: [
    // Barre de recherche
    Padding(
      padding: const EdgeInsets.all(16),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Rechercher un produit...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: IconButton(
            icon: const Icon(Icons.clear),
            onPressed: () {
              _searchController.clear();
              setState(() {
                _searchQuery = '';
              });
            },
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onChanged: (value) {
          setState(() {
            _searchQuery = value;
          });
        },
      ),
    ),

    // Filtre par catégorie
    Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: CategoryFilterBar(
        categories: _categories,
        selectedCategory: _selectedCategory,
        oncategorySelected: (category) {
          setState(() {
            _selectedCategory = category;
          });
        },
      ),
    ),

    const SizedBox(height: 12),

    // Liste des produits
    Expanded(
      child: products.isEmpty
          ? const Center(
              child: Text('Aucun produit trouvé'),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: products.length,
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.75,
              ),
              itemBuilder: (context, index) {
              final product = products[index];

              return ProductCard(
                product: product,
                onTap: () {
                  _openProductDetail(product);
                },
                onAddToCart: () {
                  _addProduct(product);
                },
                
              );

            },
          ),
        ),
      ],
),
    );
  }
}
