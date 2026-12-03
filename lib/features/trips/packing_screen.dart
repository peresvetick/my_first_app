import 'package:flutter/material.dart';
import 'package:my_first_app/data/app_store.dart';
import 'package:my_first_app/features/sos/sos_sheet.dart';

/// Подготовка сохраняется на устройстве между запусками.
class PackingScreen extends StatelessWidget {
  const PackingScreen({super.key});
  static const items = <(String, String, String)>[
    (
      'plan',
      'Сообщить близким план',
      'Маршрут, состав группы и контрольное время возвращения.'
    ),
    (
      'weather',
      'Проверить прогноз и ограничения',
      'Погода в районе прогулки, часы работы и правила территории.'
    ),
    (
      'navigation',
      'Подготовить навигацию',
      'Офлайн-карта, сохранённый маршрут, знакомые средства ориентирования.'
    ),
    (
      'power',
      'Зарядить телефон и пауэрбанк',
      'Проверить кабель; защитить электронику от воды и холода.'
    ),
    (
      'water',
      'Взять питьевую воду',
      'Рассчитать запас по погоде, длительности и нагрузке.'
    ),
    (
      'food',
      'Положить еду и запас перекуса',
      'Выбрать удобные продукты под длительность поездки.'
    ),
    (
      'clothes',
      'Проверить одежду и обувь',
      'Защита от дождя и ветра, тёплый и сухой запасной слой.'
    ),
    ('light', 'Взять фонарь', 'Проверить работу и запас питания.'),
    (
      'aid',
      'Проверить аптечку',
      'Личные необходимые средства и комплект первой помощи, которым умеете пользоваться.'
    ),
    ('signal', 'Положить свисток', 'Держать доступным для подачи сигнала.'),
    (
      'sun',
      'Подготовить защиту от солнца',
      'Головной убор и подходящая защита для открытых участков.'
    ),
    ('trash', 'Взять пакет для мусора', 'Унести с собой всё, что принесли.'),
  ];
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Собраться на прогулку')),
        body: ValueListenableBuilder<List<String>>(
            valueListenable: AppStore().packingNotifier,
            builder: (context, checked, _) {
              final count = items.where((i) => checked.contains(i.$1)).length;
              return Center(
                  child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 760),
                      child: ListView(
                          padding: const EdgeInsets.all(20),
                          children: [
                            Text('Рюкзак готов на $count из ${items.length}',
                                style:
                                    Theme.of(context).textTheme.headlineSmall),
                            const SizedBox(height: 12),
                            LinearProgressIndicator(
                                value: count / items.length),
                            const SizedBox(height: 16),
                            const Text(
                                'Базовый список для самостоятельной прогулки. Дополните его под маршрут, сезон и потребности участников.'),
                            const SizedBox(height: 16),
                            for (final item in items)
                              Card(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  child: CheckboxListTile(
                                      value: checked.contains(item.$1),
                                      title: Text(item.$2),
                                      subtitle: Text(item.$3),
                                      onChanged: (_) async {
                                        try {
                                          await AppStore()
                                              .togglePackingItem(item.$1);
                                        } catch (_) {
                                          if (context.mounted)
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(const SnackBar(
                                                    content: Text(
                                                        'Не удалось сохранить отметку')));
                                        }
                                      })),
                            const SizedBox(height: 16),
                            OutlinedButton.icon(
                                onPressed: () => showSosSheet(context),
                                icon: const Icon(Icons.sos),
                                label: const Text('Открыть памятку SOS')),
                          ])));
            }),
      );
}
