import 'package:flutter/material.dart';

import '../services/store_service.dart';
import '../services/store_api_client.dart';
import 'checkout_screen.dart';

class CartScreen extends StatefulWidget {
  static const String routeName = '/cart';

  const CartScreen({super.key, required this.storeService});

  final StoreService storeService;

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final TextEditingController _promoController = TextEditingController();

  @override
  void dispose() {
    _promoController.dispose();
    super.dispose();
  }

  Future<void> _applyPromo() async {
    try {
      final applied = await widget.storeService.applyPromoCode(
        _promoController.text,
      );
      if (!mounted) return;
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            applied
                ? 'Code promotionnel appliqué.'
                : 'Code promotionnel invalide.',
          ),
        ),
      );
    } on StoreApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  Future<void> _checkout() async {
    final orderCreated = await Navigator.pushNamed<bool>(
      context,
      CheckoutScreen.routeName,
      arguments: widget.storeService,
    );
    if (orderCreated == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Commande enregistrée avec succès.')),
      );
      Navigator.popUntil(context, (route) => route.settings.name == '/');
    }
  }

  @override
  Widget build(BuildContext context) {
    final storeService = widget.storeService;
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
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final cartItem = items[index];
                      final product = cartItem.product;
                      final subtotal = product.price * cartItem.quantity;
                      return ListTile(
                        title: Text(product.name),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${product.price.toStringAsFixed(2)} € x ${cartItem.quantity}',
                            ),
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
                                  tooltip: 'Diminuer la quantité',
                                  icon: const Icon(Icons.remove),
                                  onPressed: () => setState(
                                    () =>
                                        storeService.updateQuantity(index, -1),
                                  ),
                                ),
                                Text(
                                  '${cartItem.quantity}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Augmenter la quantité',
                                  icon: const Icon(Icons.add),
                                  onPressed: () => setState(
                                    () => storeService.updateQuantity(index, 1),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        trailing: IconButton(
                          tooltip: 'Supprimer',
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => setState(
                            () => storeService.removeFromCart(index),
                          ),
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
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _promoController,
                              decoration: const InputDecoration(
                                labelText: 'Code promo',
                                border: OutlineInputBorder(),
                              ),
                              textCapitalization: TextCapitalization.characters,
                              onSubmitted: (_) => _applyPromo(),
                            ),
                          ),
                          const SizedBox(width: 8),
                          FilledButton(
                            onPressed: _applyPromo,
                            child: const Text('Appliquer'),
                          ),
                        ],
                      ),
                      if (storeService.appliedPromoCode != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            'Code ${storeService.appliedPromoCode} appliqué',
                          ),
                        ),
                      const SizedBox(height: 12),
                      _PriceRow(
                        label: 'Sous-total :',
                        amount: storeService.subtotal,
                      ),
                      if (storeService.discountAmount > 0)
                        _PriceRow(
                          label: 'Remise :',
                          amount: -storeService.discountAmount,
                        ),
                      _PriceRow(
                        label: 'Total :',
                        amount: storeService.totalPrice,
                        isTotal: true,
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _checkout,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.teal,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: const Text('Continuer vers la livraison'),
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

class _PriceRow extends StatelessWidget {
  const _PriceRow({
    required this.label,
    required this.amount,
    this.isTotal = false,
  });

  final String label;
  final double amount;
  final bool isTotal;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: isTotal ? 20 : 16,
      fontWeight: FontWeight.bold,
      color: isTotal ? Colors.teal : null,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text('${amount.toStringAsFixed(2)} €', style: style),
        ],
      ),
    );
  }
}
