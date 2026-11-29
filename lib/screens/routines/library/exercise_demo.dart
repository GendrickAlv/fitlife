import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/models/catalog_exercise.dart';

/// Demostración animada de un ejercicio: póster fijo y reproducción voluntaria.
///
/// - Nunca se reproduce sola (respeta movimiento reducido y evita consumo en
///   segundo plano). El vídeo se crea al pulsar Reproducir.
/// - Se pausa al cubrirse la pantalla con otra ruta o al pasar la app a
///   segundo plano, y libera el controlador al salir.
/// - Si la plataforma no reproduce vídeo (p. ej. Windows) o el archivo falla,
///   queda el póster con un aviso y las instrucciones siguen disponibles.
class ExerciseDemo extends StatefulWidget {
  const ExerciseDemo({super.key, required this.exercise});

  final CatalogExercise exercise;

  @override
  State<ExerciseDemo> createState() => _ExerciseDemoState();
}

enum _DemoState { poster, loading, ready, unavailable }

class _ExerciseDemoState extends State<ExerciseDemo>
    with WidgetsBindingObserver {
  VideoPlayerController? _controller;
  _DemoState _state = _DemoState.poster;

  ExerciseMedia? get _media => widget.exercise.media;

  /// Plataformas donde `video_player` tiene implementación oficial.
  static bool get _platformSupportsVideo =>
      kIsWeb ||
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Otra ruta encima (p. ej. el formulario): pausar.
    if (!(ModalRoute.isCurrentOf(context) ?? true)) _pause();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _pause();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  void _pause() {
    final c = _controller;
    if (c != null && c.value.isPlaying) {
      c.pause();
      if (mounted) setState(() {});
    }
  }

  Future<void> _toggle() async {
    final media = _media;
    if (media == null) return;
    final existing = _controller;
    if (existing != null) {
      existing.value.isPlaying ? await existing.pause() : await existing.play();
      if (mounted) setState(() {});
      return;
    }
    if (!_platformSupportsVideo) {
      setState(() => _state = _DemoState.unavailable);
      return;
    }
    setState(() => _state = _DemoState.loading);
    final controller = VideoPlayerController.asset(
      media.video,
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
    );
    try {
      // Si el reproductor nativo no responde, no dejar la carga colgada.
      await controller.initialize().timeout(const Duration(seconds: 8));
      await controller.setVolume(0);
      await controller.setLooping(true);
      if (!mounted) {
        await controller.dispose();
        return;
      }
      _controller = controller;
      await controller.play();
      if (mounted) setState(() => _state = _DemoState.ready);
    } catch (_) {
      if (mounted) setState(() => _state = _DemoState.unavailable);
      // Liberar sin esperar: un reproductor que no respondió tampoco
      // garantiza responder al cierre.
      unawaited(controller.dispose().catchError((Object _) {}));
    }
  }

  @override
  Widget build(BuildContext context) {
    final media = _media;
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    if (media == null) {
      return _Placeholder(
        text:
            'Demostración no disponible para este ejercicio. '
            'Sigue los pasos de abajo.',
        color: colors.training.surface,
      );
    }
    final controller = _controller;
    final playing = controller?.value.isPlaying ?? false;
    final showVideo = _state == _DemoState.ready && controller != null;
    final label = playing ? 'Pausar demostración' : 'Reproducir demostración';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: AspectRatio(
            aspectRatio: 1,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (showVideo)
                  VideoPlayer(controller)
                else
                  Image.asset(
                    media.poster,
                    fit: BoxFit.cover,
                    semanticLabel:
                        'Ilustración de ${widget.exercise.name}, posición clave',
                    errorBuilder: (_, _, _) =>
                        ColoredBox(color: colors.training.surface),
                  ),
                if (_state == _DemoState.loading)
                  const Center(child: CircularProgressIndicator()),
                Positioned(
                  right: 12,
                  bottom: 12,
                  child: Semantics(
                    button: true,
                    label: label,
                    excludeSemantics: true,
                    child: FilledButton.icon(
                      onPressed:
                          _state == _DemoState.loading ||
                              _state == _DemoState.unavailable
                          ? null
                          : _toggle,
                      icon: Icon(playing ? Icons.pause : Icons.play_arrow),
                      label: Text(playing ? 'Pausar' : 'Reproducir'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_state == _DemoState.unavailable)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Semantics(
              liveRegion: true,
              child: Text(
                'El vídeo no se puede reproducir en este dispositivo. '
                'La ilustración muestra la posición clave.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
  );
}
