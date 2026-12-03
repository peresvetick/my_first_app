import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:my_first_app/data/app_store.dart';
import 'expedition_progress.dart';

class TravelPassportScreen extends StatelessWidget {
  const TravelPassportScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Мои открытия')),
        body: ValueListenableBuilder<Map<String, Map<String, dynamic>>>(
          valueListenable: AppStore().visitsNotifier,
          builder: (context, visits, _) {
            final regions = visits.values
                .map((v) => '${v['region'] ?? ''}')
                .where((r) => r.isNotEmpty)
                .toSet()
                .toList()
              ..sort();
            final badges = <(String, bool)>[
              ('Первый выход', visits.isNotEmpty),
              ('Следопыт · 5 мест', visits.length >= 5),
              ('Покоритель регионов · 3 региона', regions.length >= 3),
              ('Большое путешествие · 10 мест', visits.length >= 10),
            ];
            return Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 850),
                    child:
                        ListView(padding: const EdgeInsets.all(20), children: [
                      const ExpeditionProgress(),
                      const SizedBox(height: 20),
                      Text('${visits.length} мест · ${regions.length} регионов',
                          style: Theme.of(context).textTheme.headlineSmall),
                      const SizedBox(height: 8),
                      const Text(
                          'Ваши личные отметки посещения. Добавляйте открытия кнопкой «Я здесь был» в подборке поездок.'),
                      const SizedBox(height: 16),
                      ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: SizedBox(
                              height: 300,
                              child: FlutterMap(
                                options: const MapOptions(
                                    initialCenter: LatLng(59, 70),
                                    initialZoom: 3),
                                children: [
                                  TileLayer(
                                      urlTemplate:
                                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                      userAgentPackageName: 'naturehub'),
                                  MarkerLayer(markers: [
                                    for (final visit in visits.values)
                                      if (visit['lat'] is num &&
                                          visit['lng'] is num)
                                        Marker(
                                            point: LatLng(
                                                (visit['lat'] as num)
                                                    .toDouble(),
                                                (visit['lng'] as num)
                                                    .toDouble()),
                                            width: 44,
                                            height: 44,
                                            child: Tooltip(
                                                message: '${visit['name']}',
                                                child: const Icon(
                                                    Icons.beenhere,
                                                    color: Color(0xFFBD4F16),
                                                    size: 32)))
                                  ]),
                                  const RichAttributionWidget(attributions: [
                                    TextSourceAttribution(
                                        'OpenStreetMap contributors')
                                  ]),
                                ],
                              ))),
                      const SizedBox(height: 16),
                      Wrap(spacing: 8, runSpacing: 8, children: [
                        for (final region in regions)
                          Chip(
                              avatar: const Icon(Icons.public, size: 16),
                              label: Text(region))
                      ]),
                      const SizedBox(height: 16),
                      for (final badge in badges)
                        Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                                leading: Icon(badge.$2
                                    ? Icons.emoji_events
                                    : Icons.lock_outline),
                                title: Text(badge.$1),
                                subtitle: Text(badge.$2
                                    ? 'Получено'
                                    : 'Впереди новые открытия'))),
                      for (final visit in visits.values.toList().reversed)
                        ListTile(
                            leading: const Icon(Icons.place_outlined),
                            title: Text('${visit['name']}'),
                            subtitle: Text('${visit['region'] ?? ''}')),
                    ])));
          },
        ),
      );
}
