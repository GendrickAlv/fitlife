import 'package:fitlife/core/theme/app_theme.dart';
import 'package:fitlife/features/wellness/wellness.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrapApp({
  required Widget home,
  ThemeData? theme,
  double textScale = 1.0,
}) {
  return MaterialApp(
    theme: theme ?? AppTheme.light,
    locale: const Locale('es'),
    home: MediaQuery(
      data: MediaQueryData(
        size: const Size(360, 800),
        textScaler: TextScaler.linear(textScale),
      ),
      child: home,
    ),
  );
}

void main() {
  group('WellnessCatalogScreen — filtros, destacado y navegación', () {
    testWidgets(
      'muestra consejo destacado determinista según fecha inyectada',
      (tester) async {
        final dateA = DateTime(2026, 11, 30);
        final dateB = DateTime(2026, 12, 1);
        final expectedA = WellnessCatalog.featuredTipForDate(clock: dateA)!;
        final expectedB = WellnessCatalog.featuredTipForDate(clock: dateB)!;
        expect(expectedA.id, isNot(expectedB.id));

        await tester.pumpWidget(
          _wrapApp(home: WellnessCatalogScreen(currentDate: dateA)),
        );

        expect(find.text('Consejo del día'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(FeaturedWellnessCard),
            matching: find.text(expectedA.title),
          ),
          findsOneWidget,
        );

        await tester.pumpWidget(
          _wrapApp(home: WellnessCatalogScreen(currentDate: dateB)),
        );

        expect(
          find.descendant(
            of: find.byType(FeaturedWellnessCard),
            matching: find.text(expectedB.title),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('filtra por categoría y restablece a Todos', (tester) async {
      await tester.pumpWidget(
        _wrapApp(
          home: WellnessCatalogScreen(currentDate: DateTime(2026, 11, 30)),
        ),
      );

      expect(
        find.byType(WellnessTipCard),
        findsNWidgets(WellnessCatalog.approvedTips().length),
      );

      await tester.tap(find.widgetWithText(FilterChip, 'Hidratación'));
      await tester.pumpAndSettle();

      final hydrationCount = WellnessCatalog.byCategory(
        WellnessCategory.hydration,
      ).length;
      expect(find.byType(WellnessTipCard), findsNWidgets(hydrationCount));

      await tester.tap(find.widgetWithText(FilterChip, 'Todos'));
      await tester.pumpAndSettle();

      expect(
        find.byType(WellnessTipCard),
        findsNWidgets(WellnessCatalog.approvedTips().length),
      );
    });

    testWidgets(
      'navega del catálogo al detalle y muestra fuente completa RF-11',
      (tester) async {
        final targetTip = WellnessCatalog.byCategory(WellnessCategory.mobility)
            .first;

        String? copiedUrl;
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, (call) async {
              if (call.method == 'Clipboard.setData') {
                final args = call.arguments as Map<dynamic, dynamic>;
                copiedUrl = args['text'] as String?;
              }
              return null;
            });
        addTearDown(
          () => TestDefaultBinaryMessengerBinding
              .instance
              .defaultBinaryMessenger
              .setMockMethodCallHandler(SystemChannels.platform, null),
        );

        await tester.pumpWidget(
          _wrapApp(
            home: WellnessCatalogScreen(
              currentDate: DateTime(2026, 11, 30),
              initialCategory: WellnessCategory.mobility,
            ),
          ),
        );

        final cardFinder = find.widgetWithText(
          WellnessTipCard,
          targetTip.title,
        );
        await tester.ensureVisible(cardFinder);
        await tester.tap(cardFinder);
        await tester.pumpAndSettle();

        expect(find.byType(WellnessTipDetailScreen), findsOneWidget);
        expect(find.text(targetTip.title), findsOneWidget);
        expect(find.text(targetTip.primarySource), findsOneWidget);
        expect(find.text(targetTip.institution), findsOneWidget);
        expect(find.text(targetTip.sourceUrl), findsOneWidget);
        expect(find.text(targetTip.formattedReviewedDate), findsOneWidget);
        expect(find.text(targetTip.applicability), findsOneWidget);

        final copyButton = find.widgetWithText(OutlinedButton, 'Copiar enlace');
        await tester.ensureVisible(copyButton);
        await tester.tap(copyButton);
        await tester.pumpAndSettle();

        expect(copiedUrl, targetTip.sourceUrl);
        expect(find.text('Enlace de la fuente copiado'), findsOneWidget);
      },
    );

    testWidgets(
      'excluye de la vista cualquier entrada sin fuente aprobada completa',
      (tester) async {
        final approved = WellnessCatalog.approvedTips().first;
        final unapproved = WellnessTip(
          id: 'unapproved_hidden',
          category: WellnessCategory.rest,
          title: 'Consejo sin fuente que no debe verse',
          summary: 'No aprobado',
          keyPoints: const <String>['Punto'],
          guidance: 'Texto',
          primarySource: '',
          institution: '',
          sourceUrl: '',
          reviewedAt: DateTime(2026, 11, 30),
          applicability: '',
          isApproved: false,
        );

        await tester.pumpWidget(
          _wrapApp(
            home: WellnessCatalogScreen(
              currentDate: DateTime(2026, 11, 30),
              tips: <WellnessTip>[approved, unapproved],
            ),
          ),
        );

        expect(find.text(approved.title), findsWidgets);
        expect(find.text(unapproved.title), findsNothing);

        // Si se filtra a una categoría sin entradas aprobadas, muestra EmptyState.
        await tester.tap(find.widgetWithText(FilterChip, 'Descanso'));
        await tester.pumpAndSettle();

        expect(find.text('Sin consejos en esta categoría'), findsOneWidget);
        final resetButton = find.widgetWithText(OutlinedButton, 'Ver todos');
        await tester.ensureVisible(resetButton);
        await tester.tap(resetButton);
        await tester.pumpAndSettle();
        expect(find.byType(WellnessTipCard), findsOneWidget);

        // También el detalle bloquea un objeto no aprobado pasado directamente.
        await tester.pumpWidget(
          _wrapApp(home: WellnessTipDetailScreen(tip: unapproved)),
        );
        expect(find.text('Contenido no disponible'), findsOneWidget);
        expect(find.text(unapproved.title), findsNothing);
      },
    );
  });

  group('Temas claro/oscuro, escalado de texto y accesibilidad', () {
    for (final entry in <String, ThemeData>{
      'claro': AppTheme.light,
      'oscuro': AppTheme.dark,
    }.entries) {
      testWidgets(
        'renderiza catálogo y detalle sin errores en tema ${entry.key}',
        (tester) async {
          await tester.pumpWidget(
            _wrapApp(
              theme: entry.value,
              home: WellnessCatalogScreen(currentDate: DateTime(2026, 11, 30)),
            ),
          );

          expect(tester.takeException(), isNull);
          expect(find.byType(WellnessIllustration), findsOneWidget);

          final firstCard = find.byType(WellnessTipCard).first;
          await tester.ensureVisible(firstCard);
          await tester.tap(firstCard);
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          expect(find.byType(WellnessTipDetailScreen), findsOneWidget);
          expect(find.byType(WellnessIllustration), findsOneWidget);
        },
      );
    }

    for (final scale in <double>[1.0, 1.3, 2.0]) {
      testWidgets(
        'soporta escala de texto ${(scale * 100).round()}% sin desbordamientos en 360x800',
        (tester) async {
          tester.view.physicalSize = const Size(360, 800);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.reset);

          await tester.pumpWidget(
            _wrapApp(
              textScale: scale,
              home: WellnessCatalogScreen(currentDate: DateTime(2026, 11, 30)),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          // Verificar área táctil mínima >= 48 dp en filtros y tarjetas.
          final chipSize = tester.getSize(
            find.widgetWithText(FilterChip, 'Todos'),
          );
          expect(chipSize.height, greaterThanOrEqualTo(48));

          final featuredSize = tester.getSize(
            find.byType(FeaturedWellnessCard),
          );
          expect(featuredSize.height, greaterThanOrEqualTo(48));

          final featuredFinder = find.byType(FeaturedWellnessCard);
          await tester.ensureVisible(featuredFinder);
          await tester.tap(featuredFinder);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          final copyButton = find.widgetWithText(
            OutlinedButton,
            'Copiar enlace',
          );
          await tester.ensureVisible(copyButton);
          expect(tester.getSize(copyButton).height, greaterThanOrEqualTo(48));
        },
      );
    }
  });
}
