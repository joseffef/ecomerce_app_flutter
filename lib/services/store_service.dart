import '../models/cart_item.dart';
import '../models/order.dart';
import '../models/product.dart';
import 'store_api_client.dart';

class StoreService {
  StoreService({
    StoreApiClient? apiClient,
    Iterable<Product> initialProducts = const [],
    Iterable<String> initialCategories = const [],
  }) : _apiClient = apiClient ?? StoreApiClient(),
       _catalog = List.of(initialProducts),
       _categories = List.of(initialCategories);

  final StoreApiClient _apiClient;
  final List<Product> _catalog;
  final List<String> _categories;
  final List<CartItem> _cart = [];
  final List<Product> _favorites = [];
  final Set<String> _favoriteIds = {};
  final List<Order> _orders = [];
  String? _promoCode;
  double _discountRate = 0;
  int _productLoadGeneration = 0;

  Future<void> initialize() => _apiClient.initialize();

  Future<List<Product>> loadProducts({
    String query = '',
    String category = 'Tout',
  }) async {
    final generation = ++_productLoadGeneration;
    final products = await _apiClient.fetchProducts(
      query: query,
      category: category,
    );
    if (generation == _productLoadGeneration) {
      _catalog
        ..clear()
        ..addAll(products);
    }
    return List.unmodifiable(_catalog);
  }

  Future<List<String>> loadCategories() async {
    final categories = await _apiClient.fetchCategories();
    _categories
      ..clear()
      ..addAll(categories);
    return getCategories();
  }

  List<String> getCategories() => ['Tout', ..._categories];

  List<Product> getProducts() => List.unmodifiable(_catalog);

  List<Product> filterProducts({String query = '', String category = 'Tout'}) {
    final normalizedQuery = query.trim().toLowerCase();
    return _catalog.where((product) {
      final matchesQuery =
          normalizedQuery.isEmpty ||
          product.name.toLowerCase().contains(normalizedQuery) ||
          product.category.toLowerCase().contains(normalizedQuery) ||
          product.description.toLowerCase().contains(normalizedQuery);
      final matchesCategory =
          category == 'Tout' ||
          product.category.toLowerCase() == category.toLowerCase();
      return matchesQuery && matchesCategory;
    }).toList();
  }

  Future<List<Product>> loadFavorites() async {
    final favorites = await _apiClient.fetchFavorites();
    _favoriteIds
      ..clear()
      ..addAll(favorites.map((product) => product.id));
    _favorites
      ..clear()
      ..addAll(favorites);
    return favorites;
  }

  List<Product> getFavorites() => List.unmodifiable(_favorites);

  bool isFavorite(String id) => _favoriteIds.contains(id);

  Future<void> toggleFavorite(Product product) async {
    final willBeFavorite = !_favoriteIds.contains(product.id);
    await _apiClient.setFavorite(product, favorite: willBeFavorite);
    if (willBeFavorite) {
      _favoriteIds.add(product.id);
      _favorites.add(product);
    } else {
      _favoriteIds.remove(product.id);
      _favorites.removeWhere((favorite) => favorite.id == product.id);
    }
  }

  List<CartItem> getCartItems() => _cart
      .map((item) => CartItem(product: item.product, quantity: item.quantity))
      .toList();

  int get cartCount => _cart.fold(0, (sum, item) => sum + item.quantity);

  int quantityForProduct(String productId) {
    final index = _cart.indexWhere((item) => item.product.id == productId);
    return index == -1 ? 0 : _cart[index].quantity;
  }

  double get subtotal =>
      _cart.fold(0.0, (sum, item) => sum + item.quantity * item.product.price);

  double get discountAmount => subtotal * _discountRate;

  double get totalPrice => subtotal - discountAmount;

  String? get appliedPromoCode => _promoCode;

  Future<bool> applyPromoCode(String code) async {
    final normalizedCode = code.trim().toUpperCase();
    final discountRate = await _apiClient.validatePromoCode(
      normalizedCode,
      subtotal: subtotal,
    );
    if (discountRate == null) return false;
    _promoCode = normalizedCode;
    _discountRate = discountRate;
    return true;
  }

  void removePromoCode() {
    _promoCode = null;
    _discountRate = 0;
  }

  void addToCart(Product product) {
    final index = _cart.indexWhere((item) => item.product.id == product.id);
    if (index != -1) {
      _cart[index].quantity++;
    } else {
      _cart.add(CartItem(product: product));
    }
  }

  void decrementProduct(Product product) {
    final index = _cart.indexWhere((item) => item.product.id == product.id);
    if (index != -1) updateQuantity(index, -1);
  }

  void updateQuantity(int index, int change) {
    if (index < 0 || index >= _cart.length) return;
    _cart[index].quantity += change;
    if (_cart[index].quantity <= 0) _cart.removeAt(index);
  }

  void removeFromCart(int index) {
    if (index >= 0 && index < _cart.length) _cart.removeAt(index);
  }

  Future<Order> createOrder({
    required String customerName,
    required String shippingAddress,
    required bool expressDelivery,
  }) async {
    if (_cart.isEmpty) {
      throw StateError('Impossible de créer une commande avec un panier vide.');
    }
    final items = _cart.map((item) {
      final productId = int.tryParse(item.product.id);
      if (productId == null) {
        throw StateError('Identifiant de produit invalide pour la commande.');
      }
      return {'product_id': productId, 'quantity': item.quantity};
    }).toList();

    final order = await _apiClient.createOrder(
      customerName: customerName,
      shippingAddress: shippingAddress,
      expressDelivery: expressDelivery,
      promoCode: _promoCode,
      items: items,
    );
    _orders.insert(0, order);
    clearCart();
    return order;
  }

  Future<List<Order>> loadOrders() async {
    final orders = await _apiClient.fetchOrders();
    _orders
      ..clear()
      ..addAll(orders);
    return List.unmodifiable(_orders);
  }

  List<Order> getOrders() => List.unmodifiable(_orders);

  void clearCart() {
    _cart.clear();
    removePromoCode();
  }
}
