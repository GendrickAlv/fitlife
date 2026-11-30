import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fitlife/core/theme/app_theme.dart';
import 'package:fitlife/data/models/catalog_exercise.dart';
import 'package:fitlife/data/repositories/exercise_catalog_repository.dart';
import 'package:fitlife/screens/routines/library/exercise_demo.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
// The installed video_player adapter's test boundary. No app dependency changes.
// ignore: depend_on_referenced_packages
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

class _VideoPlatform extends VideoPlayerPlatform {
  final events = <int, StreamController<VideoEvent>>{};
  final played = <int>[];
  final disposed = <int>[];

  int get latest => events.keys.last;

  void ready() {
    events[latest]!.add(
      VideoEvent(
        eventType: VideoEventType.initialized,
        duration: const Duration(seconds: 6),
        size: const Size(512, 512),
      ),
    );
  }

  void error() => events[latest]!.addError(
    PlatformException(code: 'decode', message: 'Synthetic decoding error'),
  );

  @override
  Future<void> init() async {}

  @override
  Future<int> createWithOptions(VideoCreationOptions options) async {
    final id = events.length + 1;
    events[id] = StreamController<VideoEvent>(onCancel: () async {});
    return id;
  }

  @override
  Stream<VideoEvent> videoEventsFor(int playerId) => events[playerId]!.stream;

  @override
  Future<void> dispose(int playerId) async {
    disposed.add(playerId);
    await events[playerId]!.close();
  }

  @override
  Future<void> play(int playerId) async => played.add(playerId);

  @override
  Future<void> pause(int playerId) async {}

  @override
  Future<void> setMixWithOthers(bool mixWithOthers) async {}

  @override
  Future<void> setLooping(int playerId, bool looping) async {}

  @override
  Future<void> setVolume(int playerId, double volume) async {}

  @override
  Future<void> setPlaybackSpeed(int playerId, double speed) async {}

  @override
  Future<void> setPreventsDisplaySleepDuringVideoPlayback(
    int playerId,
    bool preventsDisplaySleepDuringVideoPlayback,
  ) async {}

  @override
  Future<Duration> getPosition(int playerId) async => Duration.zero;

  @override
  Widget buildViewWithOptions(VideoViewOptions options) =>
      const ColoredBox(color: Colors.black);
}

Map<String, Object?> _json(String path) =>
    (jsonDecode(File(path).readAsStringSync()) as Map).cast<String, Object?>();

void main() {
  const id = 'strength_push_up';
  final catalog = ExerciseCatalog.fromJson(
    catalog: _json(ExerciseCatalogRepository.catalogAsset),
    templates: _json(ExerciseCatalogRepository.templatesAsset),
    manifest: _json(ExerciseCatalogRepository.manifestAsset),
  );
  late _VideoPlatform platform;
  setUp(() {
    final original = VideoPlayerPlatform.instance;
    platform = _VideoPlatform();
    VideoPlayerPlatform.instance = platform;
    addTearDown(() => VideoPlayerPlatform.instance = original);
  });

  Future<void> open(WidgetTester tester) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 280,
              child: ExerciseDemo(exercise: catalog.byId(id)!),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> tapPlay(WidgetTester tester) async {
    await tester.tap(find.text('Reproducir'));
    await tester.pump();
  }

  testWidgets('terminar de cargar en segundo plano no inicia el vídeo', (
    tester,
  ) async {
    await open(tester);
    expect(platform.events, isEmpty);
    await tapPlay(tester);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    platform.ready();
    await tester.pump();
    final playedInBackground = platform.played.toList();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    expect(playedInBackground, isEmpty);
    expect(platform.played, isEmpty);
  });

  testWidgets('cubrir la ficha durante la carga cancela el inicio', (
    tester,
  ) async {
    await open(tester);
    await tapPlay(tester);

    final nav = Navigator.of(tester.element(find.byType(ExerciseDemo)));
    unawaited(
      nav.push<void>(
        MaterialPageRoute(
          builder: (_) => const Scaffold(body: Text('Otra ruta')),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    platform.ready();
    await tester.pump();
    expect(platform.played, isEmpty);

    nav.pop();
    await tester.pumpAndSettle();
    expect(platform.played, isEmpty);
    await tapPlay(tester);
    expect(platform.played, [1]);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    expect(platform.disposed, [1]);
  });

  testWidgets('segundo plano pausa y el usuario reanuda explícitamente', (
    tester,
  ) async {
    await open(tester);
    await tapPlay(tester);
    platform.ready();
    await tester.pump();
    expect(find.text('Pausar'), findsOneWidget);
    await tester.tap(find.text('Pausar'));
    await tester.pump();
    await tapPlay(tester);
    expect(platform.played, [1, 1]);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(platform.played, [1, 1]);
    expect(find.text('Reproducir'), findsOneWidget);
    await tapPlay(tester);
    expect(platform.played, [1, 1, 1]);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('salir de la ficha aún en carga libera el controlador', (
    tester,
  ) async {
    await open(tester);
    await tapPlay(tester);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    expect(platform.played, isEmpty);
    expect(platform.disposed, [1]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('un error de decodificación tras iniciar vuelve al póster', (
    tester,
  ) async {
    await open(tester);
    await tapPlay(tester);
    platform.ready();
    await tester.pump();
    expect(find.text('Pausar'), findsOneWidget);
    platform.error();
    await tester.pump();

    expect(
      find.textContaining('El vídeo no se puede reproducir'),
      findsOneWidget,
    );
    expect(find.byType(Image), findsOneWidget);
    expect(platform.disposed, [1]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('una carga sin respuesta muestra el póster tras ocho segundos', (
    tester,
  ) async {
    await open(tester);
    await tapPlay(tester);
    await tester.pump(const Duration(seconds: 8));
    expect(
      find.textContaining('El vídeo no se puede reproducir'),
      findsOneWidget,
    );
    expect(find.byType(Image), findsOneWidget);
    expect(platform.played, isEmpty);
    expect(platform.disposed, [1]);
  });
}
