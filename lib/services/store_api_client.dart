import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/order.dart';
import '../models/product.dart';

class StoreApiException implements Exception {
  const StoreApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class StoreApiClient {
  StoreApiClient({
    http.Client? client,
    Uri? baseUri,
    this.requestTimeout = const Duration(seconds: 45),
    Future<SharedPreferences> Function()? preferencesLoader,
  }) : _client = client ?? http.Client(),
       baseUri = _withTrailingSlash(baseUri ?? _defaultBaseUri),
       _preferencesLoader = preferencesLoader ?? SharedPreferences.getInstance;

  static const _apiBaseUrl = String.fromEnvironment('API_BASE_URL');
  static const _clientIdKey = 'store_api_client_id';

  final http.Client _client;
  final Duration requestTimeout;
  final Future<SharedPreferences> Function() _preferencesLoader;
  final Uri baseUri;
  Future<String>? _clientIdFuture;

  static Uri get _defaultBaseUri {
    if (_apiBaseUrl.trim().isNotEmpty) {
      return Uri.parse(_apiBaseUrl.trim());
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return Uri.parse('http://10.0.2.2:8000/api/');
    }
    return Uri.parse('http://127.0.0.1:8000/api/');
  }

  static Uri _withTrailingSlash(Uri uri) {
    return uri.path.endsWith('/') ? uri : uri.replace(path: '${uri.path}/');
  }

  Uri get _originUri => baseUri.replace(path: '/', query: null, fragment: null);

  Future<void> initialize() async {
    await _clientId();
  }

  Future<List<Product>> fetchProducts({
    String query = '',
    String category = 'Tout',
  }) async {
    final uri = baseUri
        .resolve('products')
        .replace(
          queryParameters: {
            if (query.trim().isNotEmpty) 'search': query.trim(),
            if (category != 'Tout') 'category': category,
          },
        );
    final response = await _request('GET', uri);
    final data = response['data'] as List<dynamic>? ?? const [];
    return data
        .map(
          (item) => Product.fromJson(
            Map<String, dynamic>.from(item as Map),
            apiBaseUri: _originUri,
          ),
        )
        .toList();
  }

  Future<List<String>> fetchCategories() async {
    final response = await _request('GET', baseUri.resolve('categories'));
    final data = response['data'] as List<dynamic>? ?? const [];
    return data
        .map((item) => (item as Map<String, dynamic>)['name'] as String)
        .toList();
  }

  Future<List<Product>> fetchFavorites() async {
    final response = await _request(
      'GET',
      baseUri.resolve('favorites'),
      requiresClientId: true,
    );
    final data = response['data'] as List<dynamic>? ?? const [];
    return data
        .map(
          (item) => Product.fromJson(
            Map<String, dynamic>.from(item as Map),
            apiBaseUri: _originUri,
          ),
        )
        .toList();
  }

  Future<void> setFavorite(Product product, {required bool favorite}) async {
    final uri = baseUri.resolve(
      'favorites/${Uri.encodeComponent(product.slug)}',
    );
    await _request(favorite ? 'POST' : 'DELETE', uri, requiresClientId: true);
  }

  Future<double?> validatePromoCode(
    String code, {
    required double subtotal,
  }) async {
    final response = await _request(
      'POST',
      baseUri.resolve('promotions/validate'),
      body: {'code': code, 'subtotal': subtotal},
    );
    final data = response['data'] as Map<String, dynamic>;
    return (data['discount_percent'] as num).toDouble() / 100;
  }

  Future<Order> createOrder({
    required String customerName,
    required String shippingAddress,
    required bool expressDelivery,
    required String? promoCode,
    required List<Map<String, int>> items,
  }) async {
    final response = await _request(
      'POST',
      baseUri.resolve('orders'),
      requiresClientId: true,
      body: {
        'customer_name': customerName,
        'shipping_address': shippingAddress,
        'shipping_method': expressDelivery ? 'express' : 'standard',
        ...?promoCode == null ? null : {'promo_code': promoCode},
        'items': items,
      },
    );
    return Order.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<List<Order>> fetchOrders() async {
    final orders = <Order>[];
    var page = 1;
    var lastPage = 1;

    do {
      final response = await _request(
        'GET',
        baseUri.resolve('orders').replace(queryParameters: {'page': '$page'}),
        requiresClientId: true,
      );
      final data = response['data'] as List<dynamic>? ?? const [];
      orders.addAll(
        data.map(
          (item) => Order.fromJson(Map<String, dynamic>.from(item as Map)),
        ),
      );
      final meta = response['meta'] as Map<String, dynamic>?;
      lastPage = (meta?['last_page'] as num?)?.toInt() ?? page;
      page++;
    } while (page <= lastPage);

    return orders;
  }

  Future<Map<String, dynamic>> _request(
    String method,
    Uri uri, {
    bool requiresClientId = false,
    Map<String, Object?>? body,
  }) async {
    final headers = <String, String>{'Accept': 'application/json'};
    if (body != null) headers['Content-Type'] = 'application/json';
    if (requiresClientId) headers['X-Client-Id'] = await _clientId();

    late final http.Response response;
    try {
      final request = http.Request(method, uri)..headers.addAll(headers);
      if (body != null) request.body = jsonEncode(body);
      final streamed = await _client.send(request).timeout(requestTimeout);
      response = await http.Response.fromStream(
        streamed,
      ).timeout(requestTimeout);
    } on TimeoutException {
      throw const StoreApiException(
        'Le serveur met trop de temps à répondre. Réessaie.',
      );
    } on http.ClientException {
      throw const StoreApiException(
        'Impossible de joindre le serveur. Vérifie que Laravel est démarré et que l’adresse API est correcte.',
      );
    }

    Map<String, dynamic> payload = {};
    if (response.bodyBytes.isNotEmpty) {
      try {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));
        if (decoded is Map<String, dynamic>) payload = decoded;
      } on FormatException {
        throw StoreApiException(
          'Le serveur a renvoyé une réponse invalide (HTTP ${response.statusCode}).',
        );
      }
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StoreApiException(
        payload['message'] as String? ??
            'Erreur du serveur (HTTP ${response.statusCode}).',
      );
    }
    return payload;
  }

  Future<String> _clientId() {
    return _clientIdFuture ??= _loadOrCreateClientId();
  }

  Future<String> _loadOrCreateClientId() async {
    final preferences = await _preferencesLoader();
    final existing = preferences.getString(_clientIdKey);
    if (existing != null && existing.isNotEmpty) return existing;

    final bytes = List<int>.generate(16, (_) => Random.secure().nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0'));
    final compact = hex.join();
    final clientId =
        '${compact.substring(0, 8)}-${compact.substring(8, 12)}-'
        '${compact.substring(12, 16)}-${compact.substring(16, 20)}-'
        '${compact.substring(20)}';
    await preferences.setString(_clientIdKey, clientId);
    return clientId;
  }
}
