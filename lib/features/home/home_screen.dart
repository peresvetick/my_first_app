import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:my_first_app/app/theme/app_theme.dart';
import 'package:my_first_app/data/app_store.dart';
import 'package:my_first_app/data/models/models.dart';
import 'package:my_first_app/data/models/trip_place.dart';
import 'package:my_first_app/features/catalog/catalog_screens.dart';
import 'package:my_first_app/features/map/map_screen.dart';
import 'package:my_first_app/features/resorts/resorts_screen.dart';
import 'package:my_first_app/features/trips/trips_screen.dart';
import 'package:my_first_app/features/learn/learn_screens.dart';
import 'package:my_first_app/features/learn/expedition_progress.dart';
import 'package:my_first_app/features/profile/profile_screens.dart';
import 'package:my_first_app/features/sos/sos_sheet.dart';
import 'package:my_first_app/features/learn/travel_passport.dart';
import 'package:my_first_app/services/weather_service.dart';
import 'nature_slideshow.dart';
import 'package:my_first_app/features/trips/packing_screen.dart';

/// Главная объединяет существующие экраны и использует общие данные Hive.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _open(BuildContext context, Widget page) async {
    final result = await Navigator.of(context).push(natureRoute(page));
    // Возвращённая точка остаётся доступной на отдельном экране карты.
    if (result is LatLng && context.mounted) {
      await Navigator.of(context)
          .push(natureRoute(MapScreen(initialPlace: result)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final store = AppStore();
    return Scaffold(
      appBar: AppBar(title: const Text('NatureHub'), actions: [
        IconButton(
            tooltip: 'Настройки',
            onPressed: () => _open(context, const SettingsScreen()),
            icon: const Icon(Icons.tune)),
        TextButton(
            onPressed: () => showSosSheet(context),
            child: Text('SOS',
                style: TextStyle(
                    color: colors.error, fontWeight: FontWeight.w900))),
      ]),
      body: Center(
          child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                children: [
                  ValueListenableBuilder<String>(
                      valueListenable: store.userNameNotifier,
                      builder: (_, name, __) => Text('Привет, $name',
                          style: theme.textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w800))),
                  const SizedBox(height: 4),
                  Text('Ваш следующий выходной начинается здесь',
                      style: theme.textTheme.bodyLarge),
                  const SizedBox(height: 20),
                  const _HomeWeather(),
                  const SizedBox(height: 16),
                  Container(
                    clipBehavior: Clip.antiAlias,
                    decoration:
                        BoxDecoration(borderRadius: BorderRadius.circular(28)),
                    child: Stack(children: [
                      const Positioned.fill(child: NatureSlideshow()),
                      Positioned.fill(
                          child: DecoratedBox(
                              decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                      colors: [
                            Colors.black.withValues(alpha: .8),
                            Colors.black.withValues(alpha: .25)
                          ],
                                      begin: Alignment.bottomLeft,
                                      end: Alignment.topRight)))),
                      Padding(
                          padding: const EdgeInsets.all(28),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('БЛИЖЕ К ПРИРОДЕ',
                                    style: TextStyle(
                                        color: Colors.white70,
                                        letterSpacing: 2)),
                                const SizedBox(height: 20),
                                const Text(
                                    'Маленькое путешествие.\nБольшая перезагрузка.',
                                    style: TextStyle(
                                        fontSize: 30,
                                        height: 1.15,
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800)),
                                const SizedBox(height: 12),
                                const Text(
                                    'Места поблизости, прогулки и новые впечатления.',
                                    style: TextStyle(color: Colors.white)),
                                const SizedBox(height: 24),
                                FilledButton.icon(
                                    style: FilledButton.styleFrom(
                                        backgroundColor:
                                            const Color(0xFFBD4F16),
                                        foregroundColor: Colors.white),
                                    onPressed: () => _open(
                                        context,
                                        TripsScreen(
                                            fallback:
                                                store.selectedWeatherPlace ??
                                                    WeatherPlace.moscow)),
                                    icon: const Icon(Icons.auto_awesome),
                                    label: const Text('Куда поехать сегодня?')),
                              ])),
                    ]),
                  ),
                  const SizedBox(height: 24),
                  Card(
                      child: ListTile(
                          leading: const Icon(Icons.backpack_outlined),
                          title: const Text('Собраться на прогулку'),
                          subtitle: const Text(
                              'Снаряжение, маршрут и связь — ничего не забыть'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => _open(context, const PackingScreen()))),
                  Wrap(spacing: 10, runSpacing: 10, children: [
                    for (final entry in <(IconData, String, Widget)>[
                      (Icons.park_outlined, 'Парки', const ParksScreen()),
                      (
                        Icons.storefront_outlined,
                        'Магазины',
                        const StoresScreen()
                      ),
                      (Icons.spa_outlined, 'Санатории', const ResortsScreen()),
                      (Icons.hiking, 'Туры', const ToursScreen()),
                      (Icons.map_outlined, 'Карта', const MapScreen()),
                      (
                        Icons.school_outlined,
                        'Испытания',
                        const CoursesScreen()
                      ),
                    ])
                      ActionChip(
                          avatar: Icon(entry.$1, size: 20),
                          label: Text(entry.$2),
                          padding: const EdgeInsets.all(12),
                          onPressed: () => _open(context, entry.$3)),
                  ]),
                  const SizedBox(height: 24),
                  Row(children: [
                    Expanded(
                        child: Text('Мои планы',
                            style: theme.textTheme.titleLarge)),
                    TextButton(
                        onPressed: () => _open(context, const PlansScreen()),
                        child: const Text('Все места →'))
                  ]),
                  ValueListenableBuilder<List<TripPlace>>(
                      valueListenable: store.plannedPlacesNotifier,
                      builder: (_, plans, __) {
                        if (plans.isEmpty)
                          return Card(
                              child: Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Icon(Icons.bookmark_border,
                                            size: 30),
                                        const SizedBox(height: 8),
                                        const Text(
                                            'Соберите свой идеальный выходной'),
                                        const Text(
                                            'Сохраняйте места из подборки — они будут ждать вас здесь.')
                                      ])));
                        return SizedBox(
                          height: 160,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: plans.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 12),
                            itemBuilder: (_, i) => SizedBox(
                                width: 240,
                                child: Card(
                                  child: ListTile(
                                    leading: Icon(Icons.bookmark,
                                        color: colors.primary),
                                    title: Text(plans[i].name,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis),
                                    subtitle: Text(plans[i].category),
                                    onTap: () =>
                                        _open(context, const PlansScreen()),
                                  ),
                                )),
                          ),
                        );
                      }),
                  const SizedBox(height: 24),
                  const ExpeditionProgress(),
                  TextButton.icon(
                      onPressed: () =>
                          _open(context, const TravelPassportScreen()),
                      icon: const Icon(Icons.public),
                      label: const Text('Мои открытия и регионы')),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                      onPressed: () => _open(context, const CoursesScreen()),
                      icon: const Icon(Icons.explore_outlined),
                      label: const Text('Продолжить экспедицию')),
                ],
              ))),
    );
  }
}

/// Запрос обновляется только при смене города, а не при перерисовке экрана.
class _HomeWeather extends StatefulWidget {
  const _HomeWeather();
  @override
  State<_HomeWeather> createState() => _HomeWeatherState();
}

class _HomeWeatherState extends State<_HomeWeather> {
  late Future<WeatherSnapshot> _forecast;
  WeatherPlace get _place =>
      AppStore().selectedWeatherPlace ?? WeatherPlace.moscow;
  @override
  void initState() {
    super.initState();
    _reload();
    AppStore().selectedWeatherPlaceNotifier.addListener(_changed);
  }

  void _reload() {
    _forecast = WeatherService().fetch(_place.lat, _place.lng);
  }

  void _changed() {
    if (mounted) setState(_reload);
  }

  @override
  void dispose() {
    AppStore().selectedWeatherPlaceNotifier.removeListener(_changed);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<WeatherSnapshot>(
        future: _forecast,
        builder: (context, snap) {
          final current = snap.data?.current;
          final temp = (current?['temperature'] as num?)?.round();
          return Card(
              child: ListTile(
            leading: const Icon(Icons.cloud_outlined),
            title: Text(_place.name),
            subtitle: Text(temp != null
                ? 'Сейчас: $temp°C'
                : snap.hasError
                    ? 'Погода временно недоступна'
                    : 'Загружаем прогноз…'),
            trailing: IconButton(
                tooltip: 'Обновить погоду',
                onPressed: () => setState(_reload),
                icon: const Icon(Icons.refresh)),
          ));
        },
      );
}
