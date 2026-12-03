import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_first_app/data/app_store.dart';
import 'package:my_first_app/data/real_poi_seeds.dart';
import 'package:my_first_app/features/catalog/catalog_screens.dart';

void main() {
  testWidgets('Парк находится по названию, фото открывается в карточке', (
    tester,
  ) async {
    final store = AppStore();
    final previous = store.parksNotifier.value;
    addTearDown(() => store.parksNotifier.value = previous);
    store.parksNotifier.value = defaultParks();

    await tester.pumpWidget(const MaterialApp(home: ParksScreen()));
    await tester.enterText(find.byType(TextField), 'куршская');
    await tester.pumpAndSettle();
    expect(find.text('Лосиный Остров'), findsNothing);
    expect(find.text('Куршская коса'), findsOneWidget);

    await tester.tap(find.text('Куршская коса'));
    await tester.pumpAndSettle();
    expect(find.byType(ParkDetailScreen), findsOneWidget);
    final image = tester.widget<Image>(find.byType(Image));
    expect((image.image as AssetImage).assetName,
        'assets/images/catalog/curonian.webp');
    expect(tester.takeException(), isNull);
  });
}
