import 'package:ecomerce_app/main.dart';
import 'package:ecomerce_app/services/store_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_store_api_client.dart';

void main() {
  testWidgets('cart continues to the checkout form', (tester) async {
    await tester.pumpWidget(
      TechStoreApp(storeService: StoreService(apiClient: FakeStoreApiClient())),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Augmenter la quantité').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.shopping_cart));
    await tester.pumpAndSettle();

    expect(find.text('Continuer vers la livraison'), findsOneWidget);
    await tester.tap(find.text('Continuer vers la livraison'));
    await tester.pumpAndSettle();

    expect(find.text('Livraison et paiement'), findsOneWidget);
    expect(find.text('Nom complet'), findsOneWidget);
  });
}
