import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:my_first_app/data/real_poi_seeds.dart';
import 'package:my_first_app/data/resort_catalog.dart';
import 'package:my_first_app/features/resorts/resorts_screen.dart';

void main() {
  test('Каждое новое место имеет уникальную карточку и координаты', () {
    final stores = defaultStores();
    final parks = defaultParks();
    expect(stores.length, 17);
    expect(parks.length, 19);
    expect(defaultTours().length, 8);
    expect(resortCatalog.length, 13);
    for (final items in [stores, parks]) {
      expect(items.map((item) => item['id']).toSet(), hasLength(items.length));
      for (final item in items) {
        expect(item['lat'], inInclusiveRange(-90, 90));
        expect(item['lng'], inInclusiveRange(-180, 180));
      }
    }
    expect(
        resortCatalog.map((resort) => resort.position).toSet(), hasLength(13));
  });

  testWidgets('Санаторий возвращает координаты в экран карты', (tester) async {
    LatLng? selected;
    await tester.pumpWidget(MaterialApp(
      home: Builder(
          builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () async {
                    selected = await Navigator.of(context).push<LatLng>(
                      MaterialPageRoute<LatLng>(
                          builder: (_) => const ResortsScreen()),
                    );
                  },
                  child: const Text('Каталог'),
                ),
              )),
    ));
    await tester.tap(find.text('Каталог'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Плаза');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Плаза'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Показать на карте'));
    await tester.pumpAndSettle();
    expect(selected, const LatLng(43.900344, 42.733354));
  });
}
