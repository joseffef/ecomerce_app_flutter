import 'package:flutter/material.dart';

import '../models/order.dart';
import '../services/store_service.dart';
import '../services/store_api_client.dart';

class OrderHistoryScreen extends StatefulWidget {
  static const String routeName = '/orders';

  const OrderHistoryScreen({super.key, required this.storeService});

  final StoreService storeService;

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  late Future<List<Order>> _orders;

  @override
  void initState() {
    super.initState();
    _orders = _loadOrders();
  }

  Future<List<Order>> _loadOrders() async {
    await widget.storeService.initialize();
    return widget.storeService.loadOrders();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historique des commandes'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Actualiser',
            onPressed: () => setState(() => _orders = _loadOrders()),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<Order>>(
        future: _orders,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            final message = snapshot.error is StoreApiException
                ? (snapshot.error! as StoreApiException).message
                : 'Impossible de charger l’historique.';
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(message, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () => setState(() => _orders = _loadOrders()),
                      child: const Text('Réessayer'),
                    ),
                  ],
                ),
              ),
            );
          }
          final orders = snapshot.data ?? const <Order>[];
          if (orders.isEmpty) {
            return const Center(child: Text('Aucune commande enregistrée.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: orders.length,
            itemBuilder: (context, index) => _OrderCard(order: orders[index]),
          );
        },
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ExpansionTile(
        title: Text('Commande du ${order.date.toLocal()}'),
        subtitle: Text(
          '${order.customerName} · ${order.totalAmount.toStringAsFixed(2)} €',
        ),
        children: [
          ListTile(
            title: const Text('Adresse de livraison'),
            subtitle: Text(order.shippingAddress),
          ),
          ...order.items.map(
            (item) => ListTile(
              title: Text(item.product.name),
              trailing: Text(
                'x${item.quantity} · ${(item.product.price * item.quantity).toStringAsFixed(2)} €',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
