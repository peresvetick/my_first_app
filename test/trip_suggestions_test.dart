import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:my_first_app/data/models/trip_place.dart';
import 'package:my_first_app/services/trip_suggestions.dart';

void main() {
  TripPlace place(int id, double lat) => TripPlace.fromCatalog('park', {
        'id': id,
        'name': 'Парк $id',
        'lat': lat,
        'lng': 37.6,
      })!;

  test('Подборка сортирует по расстоянию и исключает далёкие и дубли', () {
    final nearby = nearbyTrips(const LatLng(55.75, 37.6), [
      place(4, 56.9),
      place(3, 55.8),
      place(2, 55.751),
      place(1, 55.75),
    ]);
    expect(nearby.map((item) => item.place.key), ['park:1', 'park:3']);
    expect(nearby.first.minutes, 5);
    expect(nearby.last.minutes, greaterThan(nearby.first.minutes));
  });

  test('Сохранённое место восстанавливает координаты и идентификатор', () {
    final original = place(3, 55.8);
    final restored = TripPlace.fromMap(original.toMap());
    expect(restored?.key, original.key);
    expect(restored?.position, original.position);
    expect(TripPlace.fromCatalog('park', {'id': 5, 'lat': 'NaN', 'lng': 1}),
        isNull);
  });
}
