import 'package:ecomerce_app/services/store_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_store_api_client.dart';

void main() {
  group('StoreService', () {
    late StoreService service;
    late FakeStoreApiClient api;

    setUp(() {
      api = FakeStoreApiClient();
      service = StoreService(apiClient: api);
    });

    test(
      'groups repeated products and removes them at zero quantity',
      () async {
        await service.loadProducts();
        final product = api.products.first;
        service.addToCart(product);
        service.addToCart(product);

        expect(service.getCartItems(), hasLength(1));
        expect(service.getCartItems().single.quantity, 2);
        expect(service.cartCount, 2);

        service.updateQuantity(0, -2);
        expect(service.getCartItems(), isEmpty);
        expect(service.cartCount, 0);
      },
    );

    test('filters by case-insensitive query and category together', () async {
      await service.loadProducts();
      final products = service.filterProducts(
        query: 'CASQUE',
        category: 'Audio',
      );

      expect(products, hasLength(1));
      expect(
        service.filterProducts(query: 'casque', category: 'Bureautique'),
        isEmpty,
      );
    });

    test('toggles favorites without duplicate products', () async {
      await service.loadProducts();
      final product = api.products.first;
      await service.toggleFavorite(product);

      expect(service.isFavorite(product.id), isTrue);
      expect(service.getFavorites(), [product]);
      await service.toggleFavorite(product);
      expect(service.isFavorite(product.id), isFalse);
      expect(service.getFavorites(), isEmpty);
    });

    test('applies promo discount and records an express order', () async {
      await service.loadProducts();
      final product = api.products.first;
      service.addToCart(product);
      service.addToCart(product);

      expect(await service.applyPromoCode(' invalid '), isFalse);
      expect(await service.applyPromoCode(' flutter10 '), isTrue);
      final expectedTotal = service.totalPrice + 5;

      final order = await service.createOrder(
        customerName: 'Ada Lovelace',
        shippingAddress: '1 Rue des Tests',
        expressDelivery: true,
      );

      expect(order.totalAmount, closeTo(expectedTotal, 0.001));
      expect(order.items.single.quantity, 2);
      expect(order.customerName, 'Ada Lovelace');
      expect(service.getOrders(), [order]);
      expect(service.getCartItems(), isEmpty);
      expect(service.appliedPromoCode, isNull);
    });
  });
}
