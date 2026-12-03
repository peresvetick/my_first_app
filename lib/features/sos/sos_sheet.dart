import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:my_first_app/services/location_service.dart';

/// Окно открывается сразу, пока устройство определяет местоположение.
Future<void> showSosSheet(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => const _SosSheet(),
    );

class _SosSheet extends StatefulWidget {
  const _SosSheet();

  @override
  State<_SosSheet> createState() => _SosSheetState();
}

class _SosSheetState extends State<_SosSheet> {
  final _location = LocationService();
  LocationResult? _result;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    if (_result != null) setState(() => _result = null);
    final location = await _location.getCurrentLocation(allowCached: false);
    if (mounted) setState(() => _result = location);
  }

  String _failureMessage(LocationFailReason? reason) => switch (reason) {
        LocationFailReason.serviceDisabled =>
          'Включите геолокацию на устройстве и попробуйте снова.',
        LocationFailReason.permissionDenied ||
        LocationFailReason.permissionDeniedForever =>
          kIsWeb
              ? 'Разрешите геолокацию в настройках сайта в браузере и попробуйте снова.'
              : 'Разрешите NatureHub доступ к геопозиции и попробуйте снова.',
        LocationFailReason.timeout =>
          'Устройство не успело определить координаты. Попробуйте снова.',
        _ => 'Не удалось определить координаты устройства. Попробуйте снова.',
      };

  Future<void> _copy(String coordinates) async {
    try {
      await Clipboard.setData(ClipboardData(text: coordinates));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Координаты скопированы')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Выделите координаты, чтобы их скопировать.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final position = _result?.position;
    final coordinates = position == null
        ? null
        : '${position.latitude.toStringAsFixed(5)}, ${position.longitude.toStringAsFixed(5)}';
    final loading = _result == null;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.sos, color: colors.error, size: 32),
                const SizedBox(width: 8),
                Expanded(
                    child: Text('Экстренная помощь',
                        style: Theme.of(context).textTheme.titleLarge)),
                IconButton(
                  tooltip: 'Закрыть',
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
                'При угрозе жизни позвоните 112. Оставайтесь на месте, если это безопасно.'),
            const SizedBox(height: 16),
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.errorContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text('Координаты устройства',
                        style: TextStyle(
                            color: colors.onErrorContainer,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(height: 12),
                    if (loading) ...[
                      const CircularProgressIndicator(),
                      const SizedBox(height: 12),
                      Text('Определяем местоположение…',
                          style: TextStyle(color: colors.onErrorContainer)),
                    ] else if (coordinates != null) ...[
                      const Text('Геопозиция определена'),
                      if (_result?.accuracy case final double accuracy)
                        Text('Точность: ±${accuracy.round()} м'),
                      if (_result?.timestamp case final DateTime time)
                        Text(
                            'Получена: ${time.toLocal().hour.toString().padLeft(2, '0')}:${time.toLocal().minute.toString().padLeft(2, '0')}'),
                      SelectableText(
                        coordinates.replaceFirst(', ', '\n'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: colors.onErrorContainer,
                            fontSize: 28,
                            fontWeight: FontWeight.w800),
                      ),
                      TextButton.icon(
                        onPressed: () => _copy(coordinates),
                        icon: const Icon(Icons.copy),
                        label: const Text('Скопировать координаты'),
                      ),
                    ] else
                      Text(
                        _failureMessage(_result?.failReason),
                        textAlign: TextAlign.center,
                        style: TextStyle(color: colors.onErrorContainer),
                      ),
                  ],
                ),
              ),
            ),
            if (!loading)
              TextButton.icon(
                onPressed: _refresh,
                icon: const Icon(Icons.refresh),
                label: Text(coordinates == null
                    ? 'Попробовать снова'
                    : 'Обновить координаты'),
              ),
          ],
        ),
      ),
    );
  }
}
