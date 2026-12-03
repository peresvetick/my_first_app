import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:latlong2/latlong.dart';
import 'package:my_first_app/data/resort_catalog.dart';

class ResortsScreen extends StatefulWidget {
  const ResortsScreen({super.key});

  @override
  State<ResortsScreen> createState() => _ResortsScreenState();
}

class _ResortsScreenState extends State<ResortsScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final matches = resortCatalog
        .where((resort) => '${resort.name} ${resort.city} ${resort.region}'
            .toLowerCase()
            .contains(_query))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Санатории')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [colors.primaryContainer, colors.tertiaryContainer],
                  ),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.spa_outlined, color: colors.onPrimaryContainer),
                    const SizedBox(height: 12),
                    Text('Отдых на природе',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(color: colors.onPrimaryContainer)),
                    const SizedBox(height: 6),
                    Text('Кавказ, Алтай и побережье Балтики',
                        style: TextStyle(color: colors.onPrimaryContainer)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                onChanged: (value) =>
                    setState(() => _query = value.trim().toLowerCase()),
                decoration: const InputDecoration(
                  labelText: 'Название, город или регион',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
              const SizedBox(height: 16),
              if (matches.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('Ничего не найдено. Попробуйте другое название.',
                      textAlign: TextAlign.center),
                ),
              for (final resort in matches)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      leading: CircleAvatar(
                        backgroundColor: colors.secondaryContainer,
                        foregroundColor: colors.onSecondaryContainer,
                        child: Icon(resort.icon),
                      ),
                      title: Text(resort.name),
                      subtitle: Text('${resort.city}\n${resort.region}'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () async {
                        final position =
                            await Navigator.of(context).push<LatLng>(
                          MaterialPageRoute<LatLng>(
                            builder: (_) => ResortDetailsScreen(
                              resort: resort,
                              selectOnMap: true,
                            ),
                          ),
                        );
                        if (position != null && context.mounted) {
                          Navigator.pop(context, position);
                        }
                      },
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class ResortDetailsScreen extends StatelessWidget {
  const ResortDetailsScreen(
      {super.key, required this.resort, this.selectOnMap = false});

  final bool selectOnMap;

  final Resort resort;

  Future<void> _openSite(BuildContext context) async {
    try {
      if (await launchUrl(Uri.parse(resort.site),
          mode: LaunchMode.externalApplication)) {
        return;
      }
    } catch (error) {
      debugPrint('Не удалось открыть сайт санатория: $error');
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Не удалось открыть сайт. Адрес можно скопировать.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('О санатории')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Icon(resort.icon, size: 56, color: theme.colorScheme.primary),
              const SizedBox(height: 16),
              Text(resort.name, style: theme.textTheme.headlineMedium),
              Text('${resort.city} · ${resort.region}'),
              const SizedBox(height: 16),
              Text(resort.description, style: theme.textTheme.bodyLarge),
              const SizedBox(height: 24),
              if (selectOnMap) ...[
                FilledButton.tonalIcon(
                  onPressed: () => Navigator.pop(context, resort.position),
                  icon: const Icon(Icons.map_outlined),
                  label: const Text('Показать на карте'),
                ),
                const SizedBox(height: 8),
              ],
              FilledButton.icon(
                onPressed: () => _openSite(context),
                icon: const Icon(Icons.open_in_new),
                label: const Text('Подробнее о санатории'),
              ),
              const SizedBox(height: 8),
              SelectableText(resort.site, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}
