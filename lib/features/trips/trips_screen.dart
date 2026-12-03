import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:my_first_app/data/app_store.dart';
import 'package:my_first_app/data/models/models.dart';
import 'package:my_first_app/data/models/trip_place.dart';
import 'package:my_first_app/data/resort_catalog.dart';
import 'package:my_first_app/services/location_service.dart';
import 'package:my_first_app/services/trip_suggestions.dart';
import 'package:my_first_app/utils/app_image.dart';

const _cities = <WeatherPlace>[
  WeatherPlace.moscow,
  WeatherPlace(name: 'Санкт-Петербург', lat: 59.9386, lng: 30.3141),
  WeatherPlace(name: 'Казань', lat: 55.7887, lng: 49.1221),
  WeatherPlace(name: 'Екатеринбург', lat: 56.8389, lng: 60.6057),
  WeatherPlace(name: 'Новосибирск', lat: 55.0302, lng: 82.9204),
  WeatherPlace(name: 'Сочи', lat: 43.5855, lng: 39.7231),
  WeatherPlace(name: 'Кисловодск', lat: 43.9052, lng: 42.7168),
];

class TripsScreen extends StatefulWidget {
  const TripsScreen({super.key, required this.fallback, this.livePosition});

  final WeatherPlace fallback;
  final LatLng? livePosition;

  @override
  State<TripsScreen> createState() => _TripsScreenState();
}

class _TripsScreenState extends State<TripsScreen> {
  late WeatherPlace _city = widget.fallback;
  late LatLng? _live = widget.livePosition;
  bool _checking = false;
  bool _locationUnavailable = false;
  String _filter = 'Все места';

  @override
  void initState() {
    super.initState();
    if (widget.livePosition == null) _locate();
  }

  Future<void> _locate() async {
    setState(() {
      _checking = true;
      _locationUnavailable = false;
    });
    final position =
        await LocationService().getCurrentLocation(allowCached: false);
    if (!mounted) return;
    setState(() {
      _live = position.position;
      _checking = false;
      _locationUnavailable = _live == null;
    });
  }

  Iterable<TripPlace> _places() sync* {
    final store = AppStore();
    for (final (kind, items) in [
      ('tour', store.tours),
      ('park', store.parks)
    ]) {
      for (final item in items) {
        final place = TripPlace.fromCatalog(kind, item);
        if (place != null) yield place;
      }
    }
    for (final resort in resortCatalog) {
      yield TripPlace(
        key: 'resort:${resort.name}:${resort.city}',
        name: 'Санаторий «${resort.name}»',
        description: resort.description,
        address: resort.city,
        category: 'Санаторий',
        image: null,
        position: resort.position,
      );
    }
  }

  Future<void> _openPlans() async {
    final point = await Navigator.push<LatLng>(
        context,
        MaterialPageRoute(
          builder: (_) => const PlansScreen(),
        ));
    if (point != null && mounted) Navigator.pop(context, point);
  }

  @override
  Widget build(BuildContext context) {
    final suggestions =
        nearbyTrips(_live ?? LatLng(_city.lat, _city.lng), _places())
            .where((trip) => switch (_filter) {
                  'До 30 минут' => trip.minutes <= 30,
                  'До 1 часа' => trip.minutes <= 60,
                  'Парки' => trip.place.key.startsWith('park:'),
                  'Санатории' => trip.place.key.startsWith('resort:'),
                  _ => true,
                })
            .toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Куда поехать сегодня?'),
        actions: [
          IconButton(
            tooltip: 'Мои планы',
            icon: const Icon(Icons.bookmarks_outlined),
            onPressed: _openPlans,
          )
        ],
      ),
      body: _TripList(children: [
        Text('Выберите настроение для прогулки',
            style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        Wrap(spacing: 8, children: [
          for (final label in [
            'Все места',
            'До 30 минут',
            'До 1 часа',
            'Парки',
            'Санатории'
          ])
            ChoiceChip(
                label: Text(label),
                selected: _filter == label,
                onSelected: (_) => setState(() => _filter = label))
        ]),
        Wrap(spacing: 8, runSpacing: 4, children: [
          PopupMenuButton<WeatherPlace>(
            tooltip: 'Выбрать город',
            onSelected: (city) => setState(() {
              _city = city;
              _live = null;
              _locationUnavailable = false;
            }),
            enabled: !_checking,
            itemBuilder: (_) => [
              for (final city in _cities)
                PopupMenuItem(value: city, child: Text(city.name)),
            ],
            child: Chip(
              avatar: const Icon(Icons.location_on_outlined, size: 18),
              label: Text(_live != null
                  ? 'Моё местоположение'
                  : '${_city.name} · от центра'),
            ),
          ),
          TextButton.icon(
            onPressed: _checking ? null : _locate,
            icon: const Icon(Icons.my_location),
            label: Text(_checking
                ? 'Определяем геопозицию…'
                : 'Использовать геопозицию'),
          ),
        ]),
        if (_locationUnavailable)
          const Text(
              'Геопозиция недоступна. Подборка рассчитана от центра выбранного города.'),
        const SizedBox(height: 8),
        const Text(
            'Время на машине приблизительное, без учёта дорог и пробок. Расстояние указано по прямой.'),
        const SizedBox(height: 12),
        if (suggestions.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Text(
                'Нет подходящих мест. Измените фильтр или выберите другой город.'),
          ),
        for (final suggestion in suggestions)
          _TripCard(
            place: suggestion.place,
            travel:
                '${suggestion.km.toStringAsFixed(1)} км · ≈ ${suggestion.minutes} мин на машине',
          ),
      ]),
    );
  }
}

class PlansScreen extends StatelessWidget {
  const PlansScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Мои планы')),
        body: ValueListenableBuilder<List<TripPlace>>(
          valueListenable: AppStore().plannedPlacesNotifier,
          builder: (context, plans, _) => _TripList(children: [
            if (plans.isEmpty)
              const Text(
                'Здесь будут сохранённые места. Добавьте их из подборки «Куда поехать сегодня?» на карте.',
              ),
            for (final place in plans.reversed) _TripCard(place: place),
          ]),
        ),
      );
}

class _TripList extends StatelessWidget {
  const _TripList({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child:
              ListView(padding: const EdgeInsets.all(16), children: children),
        ),
      );
}

class _TripCard extends StatelessWidget {
  const _TripCard({required this.place, this.travel});

  final TripPlace place;
  final String? travel;

  Future<void> _visit(BuildContext context) async {
    String region = '';
    final chosen = await showDialog<String>(
        context: context,
        builder: (dialog) => AlertDialog(
              title: const Text('Я здесь был'),
              content: Column(mainAxisSize: MainAxisSize.min, children: [
                Text(place.name),
                const SizedBox(height: 12),
                TextField(
                    onChanged: (v) => region = v.trim(),
                    decoration: const InputDecoration(
                        labelText: 'Регион России',
                        hintText: 'Например, Московская область'))
              ]),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(dialog),
                    child: const Text('Отмена')),
                FilledButton(
                    onPressed: () {
                      if (region.isNotEmpty) Navigator.pop(dialog, region);
                    },
                    child: const Text('Отметить'))
              ],
            ));
    if (chosen == null) return;
    try {
      await AppStore().markVisited(place, chosen);
      if (context.mounted)
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Открытие добавлено в паспорт')));
    } catch (_) {
      if (context.mounted)
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Не удалось сохранить посещение')));
    }
  }

  Future<void> _report(BuildContext context) async {
    final reason = await showModalBottomSheet<String>(
        context: context,
        showDragHandle: true,
        builder: (sheet) => SafeArea(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
              const ListTile(title: Text('Сообщить об ошибке места')),
              for (final reason in [
                'Неверные координаты',
                'Место закрыто',
                'Ошибочное описание',
                'Дубликат'
              ])
                ListTile(
                    title: Text(reason),
                    onTap: () => Navigator.pop(sheet, reason)),
            ])));
    if (reason == null) return;
    try {
      await AppStore().reportPlace(place.key, place.name, reason);
      if (context.mounted)
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text(
                'Обращение сохранено в панели администратора этого демо')));
    } catch (_) {
      if (context.mounted)
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Не удалось сохранить обращение')));
    }
  }

  Future<void> _editNote(BuildContext context) async {
    final controller =
        TextEditingController(text: AppStore().tripNotes[place.key] ?? '');
    final note = await showDialog<String>(
        context: context,
        builder: (dialogContext) => AlertDialog(
              title: const Text('План поездки'),
              content: SizedBox(
                  width: 420,
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(place.name),
                    const SizedBox(height: 12),
                    TextField(
                        controller: controller,
                        minLines: 3,
                        maxLines: 6,
                        decoration: const InputDecoration(
                            labelText: 'Дата, заметки и что взять с собой')),
                    TextButton.icon(
                        icon: const Icon(Icons.calendar_today),
                        label: const Text('Выбрать дату'),
                        onPressed: () async {
                          final now = DateTime.now();
                          final day = await showDatePicker(
                              context: dialogContext,
                              initialDate: now,
                              firstDate: DateTime(now.year, now.month, now.day),
                              lastDate: DateTime(now.year + 2));
                          if (day != null)
                            controller.text =
                                '${day.day}.${day.month}.${day.year}\n${controller.text}';
                        }),
                  ])),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: const Text('Отмена')),
                FilledButton(
                    onPressed: () =>
                        Navigator.pop(dialogContext, controller.text.trim()),
                    child: const Text('Сохранить'))
              ],
            ));
    // Контроллер освобождается после завершения анимации диалога.
    if (note != null) {
      try {
        await AppStore().setTripNote(place.key, note);
        if (context.mounted)
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('План поездки сохранён')));
      } catch (_) {
        if (context.mounted)
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Не удалось сохранить заметку')));
      }
    }
    Future.delayed(const Duration(seconds: 1), controller.dispose);
  }

  Future<void> _toggle(BuildContext context) async {
    try {
      await AppStore().togglePlannedPlace(place);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content:
                  Text('Не удалось сохранить изменение. Попробуйте снова.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (looksLikeImagePath(place.image))
            appImage(place.image, height: 148, width: double.infinity),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (place.image?.contains('/regional-') == true)
                  Text('Фото для иллюстрации',
                      style: theme.textTheme.labelSmall),
                Text(place.category,
                    style: theme.textTheme.labelLarge
                        ?.copyWith(color: theme.colorScheme.primary)),
                const SizedBox(height: 4),
                Text(place.name, style: theme.textTheme.titleLarge),
                if (place.address.isNotEmpty) Text(place.address),
                if (travel != null) ...[
                  const SizedBox(height: 8),
                  Text(travel!, style: theme.textTheme.labelLarge),
                ],
                const SizedBox(height: 8),
                Text(place.description),
                const SizedBox(height: 8),
                Wrap(spacing: 4, children: [
                  ValueListenableBuilder<Map<String, Map<String, dynamic>>>(
                      valueListenable: AppStore().visitsNotifier,
                      builder: (_, visits, __) => TextButton.icon(
                          onPressed: () => _visit(context),
                          icon: Icon(visits.containsKey(place.key)
                              ? Icons.beenhere
                              : Icons.beenhere_outlined),
                          label: Text(visits.containsKey(place.key)
                              ? 'Посещено'
                              : 'Я здесь был'))),
                  TextButton.icon(
                      onPressed: () => _report(context),
                      icon: const Icon(Icons.flag_outlined),
                      label: const Text('Ошибка места')),
                  TextButton.icon(
                      onPressed: () => _editNote(context),
                      icon: const Icon(Icons.edit_calendar_outlined),
                      label: const Text('Дата и заметки')),
                  ValueListenableBuilder<List<TripPlace>>(
                    valueListenable: AppStore().plannedPlacesNotifier,
                    builder: (_, plans, __) {
                      final saved = plans.any((item) => item.key == place.key);
                      return FilledButton.tonalIcon(
                        onPressed: () => _toggle(context),
                        icon: Icon(saved
                            ? Icons.bookmark
                            : Icons.bookmark_add_outlined),
                        label: Text(saved ? 'Убрать из планов' : 'В мои планы'),
                      );
                    },
                  ),
                  TextButton.icon(
                    onPressed: () => Navigator.pop(context, place.position),
                    icon: const Icon(Icons.map_outlined),
                    label: const Text('На карте'),
                  ),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
