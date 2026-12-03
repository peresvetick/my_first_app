import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

/// Локальные фотографии доступны без сети; каждый запуск начинает новый порядок.
class NatureSlideshow extends StatefulWidget {
  const NatureSlideshow({super.key});
  @override
  State<NatureSlideshow> createState() => _NatureSlideshowState();
}

class _NatureSlideshowState extends State<NatureSlideshow>
    with WidgetsBindingObserver {
  final _photos = [
    'assets/images/home/mountains.webp',
    'assets/images/home/waterfall.webp',
    'assets/images/home/sunset.webp',
    'assets/images/catalog/regional-forest.webp',
    'assets/images/catalog/regional-lake.webp',
    'assets/images/catalog/regional-shore.webp',
  ]..shuffle(Random());
  Timer? _timer;
  int _index = 0;
  bool _paused = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _timer = Timer.periodic(const Duration(seconds: 9), (_) {
      if (mounted &&
          !_paused &&
          TickerMode.of(context) &&
          !MediaQuery.disableAnimationsOf(context)) {
        setState(() => _index = (_index + 1) % _photos.length);
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _paused = state != AppLifecycleState.resumed;
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 1100),
        layoutBuilder: (current, previous) => Stack(
            fit: StackFit.expand,
            children: [...previous, if (current != null) current]),
        child: Image.asset(_photos[_index],
            key: ValueKey(_photos[_index]),
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            errorBuilder: (_, __, ___) =>
                const ColoredBox(color: Color(0xFF214F38))),
      );
}
