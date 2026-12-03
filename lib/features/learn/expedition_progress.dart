import 'package:flutter/material.dart';
import 'package:my_first_app/data/app_store.dart';
import 'package:my_first_app/data/models/models.dart';

/// У каждой темы свой штамп. Повторные попытки улучшают результат темы.
class ExpeditionProgress extends StatelessWidget {
  const ExpeditionProgress({super.key, this.insideResult = false});

  final bool insideResult;

  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder<Map<String, TestResult>>(
        valueListenable: AppStore().testResultsNotifier,
        builder: (context, results, _) {
          final store = AppStore();
          final passed = results.values
              .where((result) => result.passed)
              .map((result) => store.hashtagKeyForCourse(result.courseId))
              .toSet();
          final total = availableHashtags.length;
          final complete = passed.length >= total;
          final theme = Theme.of(context);
          final colors = theme.colorScheme;
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                  colors: complete
                      ? (theme.brightness == Brightness.dark
                          ? const [Color(0xFF574115), Color(0xFF30270E)]
                          : const [Color(0xFFFFE9A0), Color(0xFFFFF6D8)])
                      : [colors.primaryContainer, colors.surfaceContainerHigh]),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(complete ? Icons.emoji_events : Icons.explore_outlined,
                    color: colors.primary),
                const SizedBox(height: 8),
                Text(
                  complete ? 'Хранитель троп' : 'Паспорт исследователя',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text('${passed.length} из $total штампов'),
                const SizedBox(height: 10),
                LinearProgressIndicator(value: passed.length / total),
                const SizedBox(height: 10),
                if (!insideResult)
                  Text(complete
                      ? 'Все четыре испытания пройдены. Открыта золотая обложка паспорта.'
                      : 'Наберите от 80% в каждой теме, чтобы получить штамп и хештег. Соберите все четыре для золотой обложки.'),
                Wrap(
                  spacing: 6,
                  children: [
                    for (final (key, title, icon) in const [
                      ('survival', 'Навигация', Icons.explore),
                      ('fishing', 'Рыбалка', Icons.set_meal),
                      ('plants', 'Растения', Icons.local_florist),
                      ('eco', 'Экология', Icons.eco),
                    ])
                      Chip(
                        avatar: Icon(
                            passed.contains(key) ? icon : Icons.lock_outline,
                            size: 16),
                        label: Text(title),
                      ),
                  ],
                ),
              ],
            ),
          );
        },
      );
}
