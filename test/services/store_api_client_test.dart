import 'dart:convert';

import 'package:ecomerce_app/services/store_api_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('loads products and resolves Laravel localhost image URLs', () async {
    late http.Request request;
    final client = StoreApiClient(
      client: MockClient((incoming) async {
        request = incoming;
        return http.Response(
          jsonEncode({
            'data': [
              {
                'id': 12,
                'name': 'Casque',
                'slug': 'casque',
                'description': 'Description',
                'price': 100,
                'image_url': 'http://localhost:8000/storage/images/casque.png',
                'category': {'id': 1, 'name': 'Audio', 'slug': 'audio'},
              },
            ],
          }),
          200,
        );
      }),
      baseUri: Uri.parse('http://10.0.2.2:8000/api/'),
    );

    final products = await client.fetchProducts(
      query: 'casque',
      category: 'Audio',
    );

    expect(request.url.queryParameters, {
      'search': 'casque',
      'category': 'Audio',
    });
    expect(products.single.id, '12');
    expect(
      products.single.imageUrl,
      'http://10.0.2.2:8000/storage/images/casque.png',
    );
    expect(products.single.imageAsset, 'assets/images/casque.png');
  });

  test(
    'sends the persisted anonymous client UUID to protected endpoints',
    () async {
      const clientId = '33333333-3333-4333-8333-333333333333';
      SharedPreferences.setMockInitialValues({'store_api_client_id': clientId});
      late http.Request request;
      final client = StoreApiClient(
        client: MockClient((incoming) async {
          request = incoming;
          return http.Response('{"data":[]}', 200);
        }),
        baseUri: Uri.parse('http://localhost:8000/api/'),
      );

      await client.initialize();
      await client.fetchFavorites();

      expect(request.headers['X-Client-Id'], clientId);
    },
  );

  test('reports timeout when an API request exceeds its deadline', () async {
    final client = StoreApiClient(
      client: MockClient((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        return http.Response('{"data":[]}', 200);
      }),
      baseUri: Uri.parse('http://localhost:8000/api/'),
      requestTimeout: const Duration(milliseconds: 5),
    );

    await expectLater(
      client.fetchProducts(),
      throwsA(
        isA<StoreApiException>().having(
          (error) => error.message,
          'message',
          contains('trop de temps'),
        ),
      ),
    );
  });
}
