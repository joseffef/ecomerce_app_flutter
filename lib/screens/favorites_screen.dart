import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/store_api_client.dart';
import '../services/store_service.dart';
import '../widgets/product_card.dart';
import 'product_detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key, required this.storeService});

  final StoreService storeService;

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await widget.storeService.initialize();
      await widget.storeService.loadFavorites();
      if (mounted) setState(() => _loading = false);
    } on StoreApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = 'Erreur au chargement des favoris : $error';
        _loading = false;
      });
    }
  }

  Future<void> _toggleFavorite(Product product) async {
    try {
      await widget.storeService.toggleFavorite(product);
      if (mounted) setState(() {});
    } on StoreApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Impossible de modifier le favori : $error')),
      );
    }
  }

  Future<void> _openProduct(Product product) async {
    final added = await Navigator.pushNamed<bool>(
      context,
      ProductDetailScreen.routeName,
      arguments: product,
    );
    if (added == true) {
      widget.storeService.addToCart(product);
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final favorites = widget.storeService.getFavorites();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes favoris'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_error!, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _loadFavorites,
                      child: const Text('Réessayer'),
                    ),
                  ],
                ),
              ),
            )
          : favorites.isEmpty
          ? const Center(child: Text('Aucun favori pour le moment.'))
          : GridView.builder(
              padding: const EdgeInsets.all(10),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.86,
              ),
              itemCount: favorites.length,
              itemBuilder: (context, index) {
                final product = favorites[index];
                return ProductCard(
                  product: product,
                  onTap: () => _openProduct(product),
                  onIncrement: () =>
                      setState(() => widget.storeService.addToCart(product)),
                  onDecrement: () => setState(
                    () => widget.storeService.decrementProduct(product),
                  ),
                  quantity: widget.storeService.quantityForProduct(product.id),
                  isFavorite: true,
                  onToggleFavorite: () {
                    _toggleFavorite(product);
                  },
                );
              },
            ),
    );
  }
}
