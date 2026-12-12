// Fichier : lib/screens/catalog_screen.dart
import 'package:flutter/material.dart';
import 'dart:async';

import '../models/product.dart';
import '../services/store_api_client.dart';
import '../services/store_service.dart';
import '../widgets/product_card.dart';
import 'cart_screen.dart';
import 'order_history_screen.dart';
import 'product_detail_screen.dart';
import '../widgets/category_filter_bar.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key, required this.storeService});

  final StoreService storeService;

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  StoreService get _storeService => widget.storeService;
  bool _loading = true;
  String? _loadError;
  List<String> _categories = const ['Tout'];
  int _loadRequestId = 0;
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _loadCatalog();
  }

  Future<void> _loadCatalog() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final categories = await _storeService.loadCategories();
      await _storeService.loadProducts(
        query: _searchQuery,
        category: _selectedCategory,
      );
      if (!mounted) return;
      setState(() {
        _categories = categories;
        _loading = false;
      });
    } on StoreApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = error.message;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = 'Erreur au chargement du catalogue : $error';
        _loading = false;
      });
    }
  }

  Future<void> _loadProducts() async {
    final requestId = ++_loadRequestId;
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      await _storeService.loadProducts(
        query: _searchQuery,
        category: _selectedCategory,
      );
      if (!mounted || requestId != _loadRequestId) return;
      setState(() => _loading = false);
    } on StoreApiException catch (error) {
      if (!mounted || requestId != _loadRequestId) return;
      setState(() {
        _loadError = error.message;
        _loading = false;
      });
    } catch (error) {
      if (!mounted || requestId != _loadRequestId) return;
      setState(() {
        _loadError = 'Erreur au chargement des produits : $error';
        _loading = false;
      });
    }
  }

  Future<void> _toggleFavorite(Product product) async {
    try {
      await _storeService.toggleFavorite(product);
      if (mounted) setState(() {});
    } on StoreApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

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

  @override
  void dispose() {
    _searchDebounce?.cancel();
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
    await Navigator.pushNamed<void>(
      context,
      CartScreen.routeName,
      arguments: _storeService,
    );
    if (mounted) setState(() {});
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
            tooltip: 'Historique des commandes',
            onPressed: () => Navigator.pushNamed(
              context,
              OrderHistoryScreen.routeName,
              arguments: _storeService,
            ),
            icon: const Icon(Icons.receipt_long),
          ),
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
                    _loadProducts();
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) {
                setState(() => _searchQuery = value);
                _searchDebounce?.cancel();
                _searchDebounce = Timer(
                  const Duration(milliseconds: 350),
                  _loadProducts,
                );
              },
            ),
          ),

          // Filtre par catégorie
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: CategoryFilterBar(
              categories: _categories,
              selectedCategory: _selectedCategory,
              onCategorySelected: (category) {
                setState(() {
                  _selectedCategory = category;
                });
                _loadProducts();
              },
            ),
          ),

          const SizedBox(height: 12),

          // Cartes des produits
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _loadError != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(_loadError!, textAlign: TextAlign.center),
                          const SizedBox(height: 12),
                          FilledButton(
                            onPressed: _loadCatalog,
                            child: const Text('Réessayer'),
                          ),
                        ],
                      ),
                    ),
                  )
                : products.isEmpty
                ? const Center(child: Text('Aucun produit trouvé'))
                : LayoutBuilder(
                    builder: (context, constraints) {
                      final columnCount = constraints.maxWidth >= 700 ? 3 : 2;
                      return GridView.builder(
                        padding: const EdgeInsets.all(10),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columnCount,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: constraints.maxWidth >= 700
                              ? 0.95
                              : 0.86,
                        ),
                        itemCount: products.length,
                        itemBuilder: (context, index) {
                          final product = products[index];

                          return ProductCard(
                            product: product,
                            onTap: () => _openProductDetail(product),
                            onIncrement: () => setState(
                              () => _storeService.addToCart(product),
                            ),
                            onDecrement: () => setState(
                              () => _storeService.decrementProduct(product),
                            ),
                            quantity: _storeService.quantityForProduct(
                              product.id,
                            ),
                            isFavorite: _storeService.isFavorite(product.id),
                            onToggleFavorite: () {
                              _toggleFavorite(product);
                            },
                          );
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
