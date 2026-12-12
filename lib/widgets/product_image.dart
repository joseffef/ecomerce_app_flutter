import 'package:flutter/material.dart';

import '../models/product.dart';

class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.product,
    required this.fallbackIcon,
    this.iconSize = 64,
  });

  final Product product;
  final IconData fallbackIcon;
  final double iconSize;

  Widget _fallback(BuildContext context, {double? size}) =>
      Icon(fallbackIcon, size: size ?? iconSize, color: Colors.indigo.shade400);

  Widget _image({
    required BoxFit fit,
    required Widget Function(BuildContext, Object, StackTrace?) onError,
  }) {
    final url = product.imageUrl;
    final networkImage = url == null
        ? null
        : Image.network(url, fit: fit, errorBuilder: onError);
    final asset = product.imageAsset;
    if (asset != null) {
      return Image.asset(
        asset,
        fit: fit,
        errorBuilder: (context, error, stackTrace) =>
            networkImage ?? onError(context, error, stackTrace),
      );
    }

    return networkImage ?? const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    final hasImage = product.imageAsset != null || product.imageUrl != null;
    if (!hasImage) return Center(child: _fallback(context));

    return Stack(
      fit: StackFit.expand,
      children: [
        Container(
          color: Colors.indigo.shade50,
          child: _image(
            fit: BoxFit.cover,
            onError: (_, _, _) => const SizedBox.shrink(),
          ),
        ),
        Opacity(
          opacity: 0.18,
          child: _image(
            fit: BoxFit.cover,
            onError: (_, _, _) => const SizedBox.shrink(),
          ),
        ),
        _image(
          fit: BoxFit.contain,
          onError: (context, error, stackTrace) =>
              Center(child: _fallback(context, size: iconSize * 0.75)),
        ),
      ],
    );
  }
}
