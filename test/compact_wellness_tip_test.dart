import 'package:fitlife/core/theme/app_theme.dart';
import 'package:fitlife/features/wellness/wellness.dart';
import 'package:fitlife/screens/dashboard/compact_wellness_tip_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final sampleTip = WellnessCatalog.featuredTipForDate(
    clock: DateTime(2026, 12, 1),
  )!;

  group('CompactWellnessTipCard', () {
    for (final scale in const [1.0, 1.3, 2.0]) {
      for (final theme in [AppTheme.light, AppTheme.dark]) {
        testWidgets(
          'renderiza sin desbordes a 360 dp, escala ${(scale * 100).round()}% y tema ${theme.brightness.name}',
          (tester) async {
            tester.view.physicalSize = const Size(360, 800);
            tester.view.devicePixelRatio = 1;
            tester.platformDispatcher.textScaleFactorTestValue = scale;
            addTearDown(tester.view.reset);
            addTearDown(
              tester.platformDispatcher.clearTextScaleFactorTestValue,
            );

            var detailTapped = 0;
            var catalogTapped = 0;

            await tester.pumpWidget(
              MaterialApp(
                theme: theme,
                home: Scaffold(
                  body: Padding(
                    padding: const EdgeInsets.all(16),
                    child: CompactWellnessTipCard(
                      tip: sampleTip,
                      onOpenDetail: () => detailTapped++,
                      onOpenCatalog: () => catalogTapped++,
                    ),
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();

            expect(tester.takeException(), isNull);
            expect(find.text('Consejo del día'), findsOneWidget);
            expect(find.text('Ver todos'), findsOneWidget);
            expect(find.text(sampleTip.title), findsOneWidget);

            final verTodos = find.widgetWithText(TextButton, 'Ver todos');
            final detailInkWell = find.byKey(
              const ValueKey('compact_wellness_tip_action'),
            );
            expect(tester.getSize(verTodos).height, greaterThanOrEqualTo(48));
            expect(
              tester.getSize(detailInkWell).height,
              greaterThanOrEqualTo(48),
            );

            await tester.tap(verTodos);
            await tester.pump();
            expect(catalogTapped, 1);
            expect(detailTapped, 0);

            await tester.tap(find.text(sampleTip.title));
            await tester.pump();
            expect(detailTapped, 1);
            expect(catalogTapped, 1);
          },
        );
      }
    }
  });
}
