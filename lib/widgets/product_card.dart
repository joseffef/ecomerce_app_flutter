// Fichier : lib/widgets/product_card.dart
import 'package:flutter/material.dart';
import '../models/product.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;
  final VoidCallback onAddToCart;

  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
    required this.onAddToCart,
  });
  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14.0),
          child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: Colors.indigo.shade50,
                child: Icon(
                  Icons.shopping_bag_outlined,
                  color: Colors.indigo.shade700,
                ),
                
              ),
              
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    
                    Text(
                      product.category.toUpperCase(),

                      style: TextStyle(
                        fontSize: 11,

                        fontWeight: FontWeight.bold,
                        color: Colors.indigo.shade400,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      product.name,

                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${product.price.toStringAsFixed(2)} €',

                      style: const TextStyle(
                        fontSize: 15,

                        fontWeight: FontWeight.bold,
                        color: Colors.teal,
                      ),
                    ),
                  ],
                ),
              ),
              
              IconButton(
                onPressed: onAddToCart,
                icon: const Icon(Icons.add_shopping_cart),
                color: Colors.indigo,
                tooltip: 'Ajouter au panier',
              ),
              
            ],
          ),
        ),
      ),
    );
  }
}
