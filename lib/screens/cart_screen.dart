// Fichier : lib/screens/cart_screen.dart
import 'package:flutter/material.dart';
import '../services/store_service.dart';



class CartScreen extends StatefulWidget {
  static const String routeName = '/cart';
  const CartScreen({super.key});
  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  Widget build(BuildContext context) {
    final storeService =
        ModalRoute.of(context)!.settings.arguments as StoreService;
    final items = storeService.getCartItems();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon Panier'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: items.isEmpty
          ? const Center(child: Text('Votre panier est vide.'))
          : Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final cartItem = items[index];
                      final product = cartItem.product;
                      final quantity = cartItem.quantity;
                      final subtotal = product.price * quantity;
                      return ListTile(
                        title: Text(product.name),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${product.price.toStringAsFixed(2)} € x $quantity'),
                            Text(
                              'Sous-total : ${subtotal.toStringAsFixed(2)} €',
                              style: const TextStyle(
                                color: Colors.teal,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove),
                              onPressed: () {
                                setState(() {
                                  storeService.updateQuantity(index, -1);
                                });
                              },
                            ),

                            Text(
                              '$quantity',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),

                            IconButton(
                              icon: const Icon(Icons.add_shopping_cart),
                              onPressed: () {
                                setState(() {
                                  storeService.updateQuantity(index, 1);
                                });
                              },
                            ),
                          ],
                        ),
                      ],    
                    ),
                    trailing: IconButton(
                      icon: const Icon(
                        Icons.delete, 
                        color: Colors.red
                      ),
                      onPressed: () => setState(() => storeService.removeFromCart(index)),
                    ),   
                  );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    border: Border(
                      top: BorderSide(color: Colors.grey.shade300),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,

                        children: [
                          const Text(
                            'Total :',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${storeService.totalPrice.toStringAsFixed(2)} €',

                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.teal,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            storeService.clearCart();

                            Navigator.pop(context, 'order_confirmed');
                          },

                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.teal,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),

                          child: const Text('Valider la commande'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
