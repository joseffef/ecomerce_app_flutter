import 'package:ecomerce_app/main.dart';
import 'package:ecomerce_app/services/store_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_store_api_client.dart';

void main() {
  testWidgets('catalog cards show product details and quantity controls', (
    tester,
  ) async {
    final service = StoreService(apiClient: FakeStoreApiClient());
    await tester.pumpWidget(TechStoreApp(storeService: service));
    await tester.pumpAndSettle();

    expect(find.text('Casque Audio Sans Fil'), findsOneWidget);
    expect(
      find.text(
        'Réduction de bruit active, autonomie de 30 heures et charge rapide USB-C.',
      ),
      findsOneWidget,
    );
    expect(find.text('129.99 €'), findsOneWidget);
    final addButton = tester.widget<IconButton>(
      find
          .ancestor(
            of: find.byTooltip('Augmenter la quantité').first,
            matching: find.byType(IconButton),
          )
          .first,
    );
    expect(addButton.iconSize, 18);

    await tester.tap(find.byTooltip('Augmenter la quantité').first);
    await tester.pumpAndSettle();
    expect(service.quantityForProduct('1'), 1);

    await tester.tap(find.byTooltip('Diminuer la quantité').first);
    await tester.pumpAndSettle();
    expect(service.quantityForProduct('1'), 0);

    await tester.tap(find.text('Casque Audio Sans Fil'));
    await tester.pumpAndSettle();
    expect(find.text('Caractéristiques'), findsOneWidget);
    expect(find.byType(Image), findsWidgets);
  });
}
