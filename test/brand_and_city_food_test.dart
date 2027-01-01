import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bugun/models/city_food.dart';
import 'package:bugun/widgets/bugun_brand_logo.dart';

void main() {
  group('CityFood.fromMap', () {
    test('maps published food fields without losing optional venue data', () {
      final food = CityFood.fromMap({
        'id': 'food-1',
        'city': 'Ankara',
        'name': 'Ankara tava',
        'short_description': 'Yöresel lezzet',
        'where_to_eat': 'Merkezdeki yerel lokantalar',
        'venue_name': 'Örnek lokanta',
        'sort_order': 2,
        'is_active': true,
      });

      expect(food.id, 'food-1');
      expect(food.city, 'Ankara');
      expect(food.name, 'Ankara tava');
      expect(food.whereToEat, 'Merkezdeki yerel lokantalar');
      expect(food.venueName, 'Örnek lokanta');
      expect(food.sortOrder, 2);
      expect(food.isActive, isTrue);
    });

    test('uses safe defaults for nullable database fields', () {
      final food = CityFood.fromMap({
        'id': 'food-2',
        'city': 'İzmir',
        'name': 'Boyoz',
      });

      expect(food.sortOrder, 1);
      expect(food.isActive, isTrue);
      expect(food.imageUrl, isNull);
      expect(food.whereToEat, isNull);
    });
  });

  testWidgets('brand logo shows a visible fallback if the wordmark is absent',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: BugunBrandLogo(fontSize: 20),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('BUGÜN'), findsOneWidget);
    expect(find.byIcon(Icons.star_rounded), findsOneWidget);
  });
}
