// Fichier : lib/services/store_service.dart
import 'package:ecomerce_app/models/cart_item.dart';

import '../models/product.dart';

class StoreService {
  final List<Product> _catalog = const [
    Product(
      id: 'p1',
      name: 'Casque Audio Sans Fil',
      category: 'Audio',
      price: 129.99,
      description:
          'Réduction de bruit active, autonomie de 30 heures et charge rapide USB-C.',
    ),
    Product(
      id: 'p2',
      name: 'Clavier Mécanique Compact',
      category: 'Accessoires',
      price: 89.50,
      description:
          'Format 75%, switchs silencieux et rétroéclairage blanc réglable.',
    ),
    Product(
      id: 'p3',
      name: 'Support PC Portable Aluminium',
      category: 'Bureautique',
      price: 39.00,
      description:
          'Ergonomique, pliable et compatible avec tous les ordinateurs de 11 à 17 pouces.',
    ),
    Product(
      id: 'p4',
      name: 'Souris Ergonomique',
      category: 'Accessoires',
      price: 54.00,
      description:
          'Capteur haute précision et connexion multi-appareils Bluetooth.',
    ),
    Product(
      id: 'p4',
      name: 'Souris Simple',
      category: 'Accessoires',
      price: 30.00,
      description:
          'connexion multi-appareils Bluetooth.',
    ),
    Product(
      id: 'p4',
      name: 'Casque',
      category: 'Accessoires',
      price: 100.00,
      description:
          'Casque bonne condition',
    ),
  ];
  
  final List<CartItem> _cart = [];
  final Set<String> _favoriteIds = {};


  List<Product> getProducts() => _catalog;

  void toggleFavorite(String id) {
    if (_favoriteIds.contains(id)) {
      _favoriteIds.remove(id);
    } else {
      _favoriteIds.add(id);
    }
  }

  bool isFavorite(String id) {
    return _favoriteIds.contains(id);
  }

  List<Product> getFavorites() {
    return _catalog
        .where((product) => _favoriteIds.contains(product.id))
        .toList();
  }

  filterProducts({
    String query = '', String category = 'Tout'
  }) {
    return _catalog.where((product) {
      final matchesQuery = product.name.toLowerCase().contains(query.toLowerCase());
      final matchesCategory = category == 'Tout' || product.category.toLowerCase() == category.toLowerCase();
    
      return matchesQuery && matchesCategory;
    }).toList();
  }

  List<CartItem> getCartItems() => List.unmodifiable(_cart);
  int get cartCount => _cart.fold(
    0,
    (sum, item) => sum + item.quantity);
  double get totalPrice => _cart.fold(
    0.0, 
    (sum, item) => sum + (item.quantity * item.product.price));
  void addToCart(Product product) {
    final index = _cart.indexWhere((item) => item.product.id == product.id);

    if (index != -1) {
      _cart[index].quantity++;
    } else {
      _cart.add(CartItem(product: product));
    }
  }

  void updateQuantity(int index, int change) {
    if (index < 0 || index >= _cart.length) return;

    _cart[index].quantity += change;

    if (_cart[index].quantity <= 0) {
      _cart.removeAt(index);
    }
  }


  void removeFromCart(int index) {
    if (index >= 0 && index < _cart.length) {
      _cart.removeAt(index);
    }
  }

  void clearCart() => _cart.clear();


}
