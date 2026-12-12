import 'package:flutter/material.dart';

import '../services/store_service.dart';
import '../services/store_api_client.dart';

class CheckoutScreen extends StatefulWidget {
  static const String routeName = '/checkout';

  const CheckoutScreen({super.key, required this.storeService});

  final StoreService storeService;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  bool _expressDelivery = false;
  bool _submitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    try {
      await widget.storeService.createOrder(
        customerName: _nameController.text.trim(),
        shippingAddress: _addressController.text.trim(),
        expressDelivery: _expressDelivery,
      );
      if (mounted) Navigator.pop(context, true);
    } on StoreApiException catch (error) {
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = widget.storeService;
    final total = service.totalPrice + (_expressDelivery ? 5 : 0);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Livraison et paiement'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nom complet',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.words,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Veuillez saisir votre nom complet.'
                  : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _addressController,
              decoration: const InputDecoration(
                labelText: 'Adresse de livraison',
                border: OutlineInputBorder(),
              ),
              minLines: 2,
              maxLines: 3,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Veuillez saisir une adresse de livraison.'
                  : null,
            ),
            const SizedBox(height: 16),
            const Text(
              'Mode de livraison',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('Standard (gratuit)')),
                ButtonSegment(value: true, label: Text('Express (+5,00 €)')),
              ],
              selected: {_expressDelivery},
              onSelectionChanged: (selection) =>
                  setState(() => _expressDelivery = selection.first),
            ),
            const SizedBox(height: 16),
            Text(
              'Total à payer : ${total.toStringAsFixed(2)} €',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.teal,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _submitting ? null : _placeOrder,
              child: _submitting
                  ? const CircularProgressIndicator()
                  : const Text('Confirmer la commande'),
            ),
          ],
        ),
      ),
    );
  }
}
