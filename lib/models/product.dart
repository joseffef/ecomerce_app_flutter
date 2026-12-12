// Fichier : lib/models/product.dart
class Product {
  final String id;
  final String slug;
  final String name;
  final String category;
  final double price;
  final String description;
  final String? imageAsset;
  final String? imageUrl;

  const Product({
    required this.id,
    required this.slug,
    required this.name,
    required this.category,
    required this.price,
    required this.description,
    this.imageAsset,
    this.imageUrl,
  });

  factory Product.fromJson(
    Map<String, dynamic> json, {
    required Uri apiBaseUri,
  }) {
    final category = json['category'] as Map<String, dynamic>? ?? const {};
    final slug = json['slug'] as String? ?? '';
    final imagePath = json['image_url'] as String?;
    final parsedImage = imagePath == null ? null : Uri.tryParse(imagePath);
    final imageUri = parsedImage == null
        ? null
        : parsedImage.hasScheme
        ? parsedImage.host == 'localhost' || parsedImage.host == '127.0.0.1'
              ? apiBaseUri.resolve(
                  '${parsedImage.path}${parsedImage.hasQuery ? '?${parsedImage.query}' : ''}',
                )
              : parsedImage
        : apiBaseUri.resolveUri(parsedImage);

    return Product(
      id: json['id'].toString(),
      slug: slug,
      name: json['name'] as String,
      category: category['name'] as String? ?? '',
      price: (json['price'] as num).toDouble(),
      description: json['description'] as String? ?? '',
      imageAsset: _assetForSlug(slug),
      imageUrl: imageUri?.toString(),
    );
  }

  static String? _assetForSlug(String slug) {
    return switch (slug) {
      'casque-audio-sans-fil' => 'assets/images/casque_audio_sans_fil.png',
      'clavier-mecanique-compact' =>
        'assets/images/clavier_mecanique_compact.png',
      'support-pc-portable-aluminium' =>
        'assets/images/support_pc_portable_aluminium.png',
      'souris-ergonomique' => 'assets/images/souris_ergonomique.png',
      'souris-simple' => 'assets/images/souris_simple.png',
      'casque' => 'assets/images/casque.png',
      _ => null,
    };
  }
}
