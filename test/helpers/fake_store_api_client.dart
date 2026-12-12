import 'package:ecomerce_app/models/order.dart';
import 'package:ecomerce_app/models/cart_item.dart';
import 'package:ecomerce_app/models/product.dart';
import 'package:ecomerce_app/services/store_api_client.dart';

class FakeStoreApiClient extends StoreApiClient {
  FakeStoreApiClient() : super(baseUri: Uri.parse('http://localhost/api/'));

  final List<Product> products = [
    const Product(
      id: '1',
      slug: 'casque-audio-sans-fil',
      name: 'Casque Audio Sans Fil',
      category: 'Audio',
      price: 129.99,
      description:
          'Réduction de bruit active, autonomie de 30 heures et charge rapide USB-C.',
      imageAsset: 'assets/images/casque_audio_sans_fil.png',
    ),
    const Product(
      id: '2',
      slug: 'clavier-mecanique-compact',
      name: 'Clavier Mécanique Compact',
      category: 'Accessoires',
      price: 89.50,
      description: 'Clavier compact.',
    ),
  ];

  final Set<String> favoriteIds = {};
  final List<Order> orders = [];

  @override
  Future<void> initialize() async {}

  @override
  Future<List<Product>> fetchProducts({
    String query = '',
    String category = 'Tout',
  }) async {
    final normalizedQuery = query.toLowerCase();
    return products.where((product) {
      return (normalizedQuery.isEmpty ||
              product.name.toLowerCase().contains(normalizedQuery)) &&
          (category == 'Tout' || product.category == category);
    }).toList();
  }

  @override
  Future<List<String>> fetchCategories() async => [
    'Audio',
    'Accessoires',
    'Bureautique',
  ];

  @override
  Future<List<Product>> fetchFavorites() async =>
      products.where((product) => favoriteIds.contains(product.id)).toList();

  @override
  Future<void> setFavorite(Product product, {required bool favorite}) async {
    if (favorite) {
      favoriteIds.add(product.id);
    } else {
      favoriteIds.remove(product.id);
    }
  }

  @override
  Future<double?> validatePromoCode(
    String code, {
    required double subtotal,
  }) async {
    return switch (code.toUpperCase()) {
      'FLUTTER10' => 0.1,
      'TECH20' => 0.2,
      _ => null,
    };
  }

  @override
  Future<Order> createOrder({
    required String customerName,
    required String shippingAddress,
    required bool expressDelivery,
    required String? promoCode,
    required List<Map<String, int>> items,
  }) async {
    final cartItems = items.map((item) {
      final product = products.firstWhere(
        (candidate) => candidate.id == '${item['product_id']}',
      );
      return CartItem(product: product, quantity: item['quantity']!);
    }).toList();
    final subtotal = cartItems.fold<double>(
      0,
      (sum, item) => sum + item.product.price * item.quantity,
    );
    final discountRate =
        await validatePromoCode(promoCode ?? '', subtotal: subtotal) ?? 0;
    final order = Order(
      id: 'test-order-${orders.length + 1}',
      date: DateTime(2026),
      items: cartItems,
      totalAmount: subtotal * (1 - discountRate) + (expressDelivery ? 5 : 0),
      customerName: customerName,
      shippingAddress: shippingAddress,
    );
    orders.insert(0, order);
    return order;
  }

  @override
  Future<List<Order>> fetchOrders() async => List.of(orders);
}
