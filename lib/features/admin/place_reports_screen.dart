import 'package:flutter/material.dart';
import 'package:my_first_app/data/app_store.dart';

/// Очередь обращений локальной демоверсии. Доступ проверяется и при сохранении.
class PlaceReportsScreen extends StatelessWidget {
  const PlaceReportsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    if (AppStore().userName != 'albert')
      return const Scaffold(
          body: Center(child: Text('Доступ только администратору')));
    return Scaffold(
      appBar: AppBar(title: const Text('Ошибки мест')),
      body: ValueListenableBuilder<List<Map<String, dynamic>>>(
          valueListenable: AppStore().placeReportsNotifier,
          builder: (_, reports, __) =>
              ListView(padding: const EdgeInsets.all(16), children: [
                const Text(
                    'Обращения сохраняются на этом устройстве. После проверки объекта отметьте обращение обработанным.'),
                if (reports.isEmpty)
                  const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text('Обращений пока нет')),
                for (final report in reports.reversed)
                  Card(
                      margin: const EdgeInsets.only(top: 12),
                      child: ListTile(
                        leading: Icon(report['status'] == 'open'
                            ? Icons.flag_outlined
                            : Icons.task_alt),
                        title: Text('${report['name']}'),
                        subtitle: Text('${report['reason']}\n${report['key']}'),
                        trailing: report['status'] == 'open'
                            ? IconButton(
                                tooltip: 'Обработано',
                                icon: const Icon(Icons.check),
                                onPressed: () async {
                                  try {
                                    await AppStore().resolvePlaceReport(
                                        report['id'] as int);
                                  } catch (_) {
                                    if (context.mounted)
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(const SnackBar(
                                              content: Text(
                                                  'Не удалось сохранить статус')));
                                  }
                                })
                            : const Text('Обработано'),
                      )),
              ])),
    );
  }
}
