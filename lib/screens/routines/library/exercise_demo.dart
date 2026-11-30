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
  Timer? _loadTimeout;
  _DemoState _state = _DemoState.poster;
  bool _foreground = true;
  bool _visibleRoute = true;
  bool _playWhenReady = false;
  bool _playing = false;

  bool get _canPlay => _foreground && _visibleRoute;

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
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    _foreground = lifecycle == null || lifecycle == AppLifecycleState.resumed;
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _visibleRoute = ModalRoute.isCurrentOf(context) ?? true;
    if (!_visibleRoute) _pause();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    if (!_foreground) _pause();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    final controller = _controller;
    _controller = null;
    if (controller != null) _release(controller);
    super.dispose();
  }

  void _pause() {
    _playWhenReady = false;
    final controller = _controller;
    if (controller != null && controller.value.isPlaying) {
      unawaited(_setPlayback(controller, play: false));
    }
  }

  void _release(VideoPlayerController controller) {
    _cancelLoadTimeout();
    controller.removeListener(_onVideoChanged);
    unawaited(controller.dispose().catchError((Object _) {}));
  }

  void _cancelLoadTimeout() {
    _loadTimeout?.cancel();
    _loadTimeout = null;
  }

  void _showFallback(VideoPlayerController controller) {
    if (!mounted || _controller != controller) return;
    setState(() {
      _controller = null;
      _playWhenReady = false;
      _playing = false;
      _state = _DemoState.unavailable;
    });
    _release(controller);
  }

  void _onVideoChanged() {
    final controller = _controller;
    if (controller == null) return;
    final value = controller.value;
    if (value.hasError) {
      _showFallback(controller);
      return;
    }
    if (value.isPlaying && !_canPlay) {
      _pause();
      return;
    }
    if (_playing != value.isPlaying) {
      setState(() => _playing = value.isPlaying);
    }
  }

  Future<void> _setPlayback(
    VideoPlayerController controller, {
    required bool play,
  }) async {
    try {
      if (play) {
        await controller.play();
      } else {
        await controller.pause();
      }
    } catch (_) {
      _showFallback(controller);
    }
  }

  Future<void> _toggle() async {
    final media = _media;
    if (media == null || !_canPlay) return;
    final existing = _controller;
    if (existing != null) {
      await _setPlayback(existing, play: !existing.value.isPlaying);
      return;
    }
    if (!_platformSupportsVideo) {
      setState(() => _state = _DemoState.unavailable);
      return;
    }

    final controller = VideoPlayerController.asset(
      media.video,
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
    );
    _controller = controller;
    _playWhenReady = true;
    controller.addListener(_onVideoChanged);
    setState(() => _state = _DemoState.loading);
    try {
      await controller.setVolume(0);
      await controller.setLooping(true);
      if (!mounted || _controller != controller) return;
      _loadTimeout = Timer(
        const Duration(seconds: 8),
        () => _showFallback(controller),
      );
      await controller.initialize();
      if (!mounted || _controller != controller) return;
      _cancelLoadTimeout();
      final shouldPlay = _playWhenReady && _canPlay;
      _playWhenReady = false;
      setState(() => _state = _DemoState.ready);
      if (shouldPlay) await _setPlayback(controller, play: true);
    } catch (_) {
      _showFallback(controller);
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
    final showVideo = _state == _DemoState.ready && controller != null;
    final canToggle =
        _state != _DemoState.loading && _state != _DemoState.unavailable;
    final label = _playing ? 'Pausar demostración' : 'Reproducir demostración';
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
                    enabled: canToggle,
                    onTap: canToggle ? _toggle : null,
                    excludeSemantics: true,
                    child: FilledButton.icon(
                      onPressed: canToggle ? _toggle : null,
                      icon: Icon(_playing ? Icons.pause : Icons.play_arrow),
                      label: Text(_playing ? 'Pausar' : 'Reproducir'),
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
