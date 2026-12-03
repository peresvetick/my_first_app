import 'package:flutter/material.dart';
import 'package:my_first_app/data/app_store.dart';

class ReportPlaceButton extends StatelessWidget {
  const ReportPlaceButton(
      {super.key, required this.placeKey, required this.name});
  final String placeKey;
  final String name;
  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: 'Сообщить об ошибке места',
        icon: const Icon(Icons.flag_outlined),
        onPressed: () async {
          final reason = await showModalBottomSheet<String>(
              context: context,
              showDragHandle: true,
              builder: (sheet) => SafeArea(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                    ListTile(title: Text(name)),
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
            await AppStore().reportPlace(placeKey, name, reason);
            if (context.mounted)
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text(
                      'Обращение сохранено в панели администратора этого демо')));
          } catch (_) {
            if (context.mounted)
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('Не удалось сохранить обращение')));
          }
        },
      );
}
