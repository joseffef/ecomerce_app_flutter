import 'cart_item.dart';
import 'product.dart';

class Order {
  final String id;
  final DateTime date;
  final List<CartItem> items;
  final double totalAmount;
  final String customerName;
  final String shippingAddress;

  Order({
    required this.id,
    required this.date,
    required List<CartItem> items,
    required this.totalAmount,
    required this.customerName,
    required this.shippingAddress,
  }) : items = List.unmodifiable(items);

  factory Order.fromJson(Map<String, dynamic> json) {
    final orderItems = (json['items'] as List<dynamic>? ?? const []).map((
      rawItem,
    ) {
      final item = rawItem as Map<String, dynamic>;
      final product = Product(
        id: item['product_id'].toString(),
        slug: '',
        name: item['product_name'] as String,
        category: '',
        price: (item['unit_price'] as num).toDouble(),
        description: '',
      );
      return CartItem(product: product, quantity: item['quantity'] as int);
    }).toList();

    return Order(
      id: json['order_number'] as String? ?? json['id'].toString(),
      date: DateTime.parse(json['created_at'] as String).toLocal(),
      items: orderItems,
      totalAmount: (json['total_amount'] as num).toDouble(),
      customerName: json['customer_name'] as String,
      shippingAddress: json['shipping_address'] as String,
    );
  }
}
