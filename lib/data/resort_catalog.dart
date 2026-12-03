import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

/// Санатории используют один каталог для списка, деталей и карты.
typedef Resort = ({
  String name,
  String city,
  String region,
  String description,
  String site,
  IconData icon,
  LatLng position,
});

const resortCatalog = <Resort>[
  (
    name: 'Русь',
    city: 'Ессентуки',
    region: 'Кавказские Минеральные Воды',
    description:
        'Санаторный отдых в Ессентуках. Подробности о размещении и программах доступны на сайте санатория.',
    site: 'https://ruskmv.ru/',
    icon: Icons.water_drop_outlined,
    position: LatLng(44.06111, 42.85454),
  ),
  (
    name: 'Россия',
    city: 'Белокуриха',
    region: 'Алтайский край',
    description:
        'Санаторий в предгорьях Алтая с оздоровительным комплексом и зонами отдыха.',
    site: 'https://www.sanrussia.ru/',
    icon: Icons.terrain,
    position: LatLng(51.98426, 84.9658),
  ),
  (
    name: 'Янтарный берег',
    city: 'Светлогорск',
    region: 'Калининградская область',
    description:
        'Санаторий на берегу Балтийского моря с дорожками для прогулок в сосновом парке.',
    site: 'https://yantarbereg.ru/',
    icon: Icons.waves,
    position: LatLng(54.9432, 20.1351),
  ),
  (
    name: 'Нарзан',
    city: 'Кисловодск',
    region: 'Ставропольский край',
    description:
        'Санаторий в Кисловодске. Условия размещения и программы можно уточнить по ссылке.',
    site: 'https://sanatory-kislovodsk.ru/narzan-sanatoriy-kislovodsk/',
    icon: Icons.spa_outlined,
    position: LatLng(43.901041, 42.717556),
  ),
  (
    name: 'Плаза',
    city: 'Кисловодск',
    region: 'Ставропольский край',
    description:
        'Санаторий в Кисловодске. Условия размещения и программы можно уточнить по ссылке.',
    site: 'https://sanatory-kislovodsk.ru/plaza-sanatoriy-kislovodsk/',
    icon: Icons.spa_outlined,
    position: LatLng(43.900344, 42.733354),
  ),
  (
    name: 'Виктория',
    city: 'Кисловодск',
    region: 'Ставропольский край',
    description:
        'Санаторий в Кисловодске. Условия размещения и программы можно уточнить по ссылке.',
    site: 'https://sanatory-kislovodsk.ru/viktoria-sanatoriy-kislovodsk/',
    icon: Icons.spa_outlined,
    position: LatLng(43.907132, 42.720828),
  ),
  (
    name: 'Центросоюз',
    city: 'Кисловодск',
    region: 'Ставропольский край',
    description:
        'Санаторий в Кисловодске. Условия размещения и программы можно уточнить по ссылке.',
    site: 'https://sanatory-kislovodsk.ru/centrosoyuz-sanatoriy-kislovodsk/',
    icon: Icons.spa_outlined,
    position: LatLng(43.897098, 42.724423),
  ),
  (
    name: 'Кругозор',
    city: 'Кисловодск',
    region: 'Ставропольский край',
    description:
        'Санаторий в Кисловодске. Условия размещения и программы можно уточнить по ссылке.',
    site: 'https://sanatory-kislovodsk.ru/krugozor-sanatoriy-kislovodsk/',
    icon: Icons.spa_outlined,
    position: LatLng(43.906514, 42.728231),
  ),
  (
    name: 'Родник',
    city: 'Кисловодск',
    region: 'Ставропольский край',
    description:
        'Санаторий в Кисловодске. Условия размещения и программы можно уточнить по ссылке.',
    site: 'https://sanatory-kislovodsk.ru/rodnik-sanatoriy-kislovodsk/',
    icon: Icons.spa_outlined,
    position: LatLng(43.889096, 42.729111),
  ),
  (
    name: 'Солнечный',
    city: 'Кисловодск',
    region: 'Ставропольский край',
    description:
        'Санаторий в Кисловодске. Условия размещения и программы можно уточнить по ссылке.',
    site: 'https://sanatory-kislovodsk.ru/solnechny-sanatoriy-kislovodsk/',
    icon: Icons.spa_outlined,
    position: LatLng(43.914977, 42.717889),
  ),
  (
    name: 'Имени Орджоникидзе',
    city: 'Кисловодск',
    region: 'Ставропольский край',
    description:
        'Санаторий в Кисловодске. Условия размещения и программы можно уточнить по ссылке.',
    site: 'https://sanatory-kislovodsk.ru/ordjonikize-sanatoriy-kislovodsk/',
    icon: Icons.spa_outlined,
    position: LatLng(43.901319, 42.737791),
  ),
  (
    name: 'Целебный Нарзан',
    city: 'Кисловодск',
    region: 'Ставропольский край',
    description:
        'Санаторий в Кисловодске. Условия размещения и программы можно уточнить по ссылке.',
    site:
        'https://sanatory-kislovodsk.ru/celebniy-narzan-sanatoriy-kislovodsk/',
    icon: Icons.spa_outlined,
    position: LatLng(43.906753, 42.721998),
  ),
  (
    name: 'Источник',
    city: 'Кисловодск',
    region: 'Ставропольский край',
    description:
        'Санаторий в Кисловодске. Условия размещения и программы можно уточнить по ссылке.',
    site: 'https://sanatory-kislovodsk.ru/istochnik-sanatoriy-kislovodsk/',
    icon: Icons.spa_outlined,
    position: LatLng(43.897173, 42.721991),
  ),
];
