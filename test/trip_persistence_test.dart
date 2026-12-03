import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:my_first_app/data/app_store.dart';
import 'package:my_first_app/data/models/trip_place.dart';

void main() {
  test('Планы и лучший результат переживают перезапуск хранилища', () async {
    final directory = await Directory.systemTemp.createTemp('naturehub_plans_');
    addTearDown(() async {
      await Hive.close();
      await directory.delete(recursive: true);
    });
    Hive.init(directory.path);
    await Hive.openBox('app_data');
    final store = AppStore();
    await store.init();
    final place = TripPlace.fromCatalog('park', store.parks.first)!;
    await store.togglePlannedPlace(place);
    await store.setTripNote(place.key, '12.12.2026\nВзять термос');
    await store.markVisited(place, 'Москва');
    await store.togglePackingItem('water');
    await store.markVisited(place, 'Москва');
    await store.reportPlace(place.key, place.name, 'Место закрыто');
    await store.reportPlace(place.key, place.name, 'Дубликат');
    const course = 'Что делать если заблудился';
    await store.saveTestResult(course, 4, 5);
    await store.saveTestResult(course, 2, 5);
    await Hive.close();
    await Hive.openBox('app_data');
    await store.init();
    expect(store.plannedPlacesNotifier.value.single.key, place.key);
    expect(store.tripNotes[place.key], '12.12.2026\nВзять термос');
    expect(store.packingNotifier.value, contains('water'));
    expect(store.visitsNotifier.value, hasLength(1));
    expect(store.visitsNotifier.value[place.key]?['region'], 'Москва');
    expect(store.placeReportsNotifier.value, hasLength(1));
    final reportId = store.placeReportsNotifier.value.single['id'] as int;
    store.userName = 'ivan';
    await expectLater(store.resolvePlaceReport(reportId), throwsStateError);
    store.userName = 'albert';
    await store.resolvePlaceReport(reportId);
    expect(store.placeReportsNotifier.value.single['status'], 'resolved');
    expect(store.testResults[course]?.percentage, 80);
    expect(store.userHashtags.where((key) => key == 'survival'), hasLength(1));
    await store.togglePlannedPlace(place);
    expect(store.plannedPlacesNotifier.value, isEmpty);
  });
}
