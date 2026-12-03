import 'package:latlong2/latlong.dart';
import 'package:my_first_app/data/models/trip_place.dart';
import 'package:my_first_app/utils/geo_utils.dart';

typedef NearbyTrip = ({TripPlace place, double km, int minutes});

/// Оценка для сравнения мест. Карта дорог и пробки в расчёт не входят.
List<NearbyTrip> nearbyTrips(LatLng origin, Iterable<TripPlace> places) {
  final ranked = [
    for (final place in places)
      (place: place, km: GeoUtils.distanceBetween(origin, place.position)),
  ]..sort((a, b) => a.km.compareTo(b.km));
  final result = <NearbyTrip>[];
  for (final candidate in ranked) {
    if (!candidate.km.isFinite || candidate.km > 60) continue;
    if (result.any((p) =>
        GeoUtils.distanceBetween(
          p.place.position,
          candidate.place.position,
        ) <
        0.3)) continue;
    // Коэффициент извилистости 1,3, средняя скорость 35 км/ч.
    final estimate = (candidate.km * 1.3 / 35 * 60 / 5).ceil() * 5;
    result.add((
      place: candidate.place,
      km: candidate.km,
      minutes: estimate < 5 ? 5 : estimate
    ));
    if (result.length == 6) break;
  }
  return result;
}
