import 'package:latlong2/latlong.dart';

class TripPlace {
  const TripPlace({
    required this.key,
    required this.name,
    required this.description,
    required this.address,
    required this.category,
    required this.image,
    required this.position,
  });

  final String key;
  final String name;
  final String description;
  final String address;
  final String category;
  final String? image;
  final LatLng position;

  static TripPlace? fromCatalog(String type, Map entry) {
    final lat = double.tryParse('${entry['lat']}');
    final lng = double.tryParse('${entry['lng']}');
    if (lat == null ||
        lng == null ||
        !lat.isFinite ||
        !lng.isFinite ||
        lat.abs() > 90 ||
        lng.abs() > 180 ||
        entry['id'] == null) return null;
    return TripPlace(
      key: '$type:${entry['id']}',
      name: '${entry['name'] ?? 'Место'}',
      description:
          '${entry['description'] ?? 'Прогуляйтесь по доступным дорожкам на территории.'}',
      address: '${entry['address'] ?? ''}',
      category: '${entry['category'] ?? 'Прогулка'}',
      image: entry['image'] is String ? entry['image'] as String : null,
      position: LatLng(lat, lng),
    );
  }

  static TripPlace? fromMap(Map entry) {
    final key = entry['key'];
    if (key is! String || !key.contains(':')) return null;
    final separator = key.indexOf(':');
    return fromCatalog(key.substring(0, separator), {
      ...entry,
      'id': key.substring(separator + 1),
    });
  }

  Map<String, dynamic> toMap() => {
        'key': key,
        'name': name,
        'description': description,
        'address': address,
        'category': category,
        'image': image,
        'lat': position.latitude,
        'lng': position.longitude,
      };
}
