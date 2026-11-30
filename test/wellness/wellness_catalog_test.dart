import 'package:fitlife/features/wellness/wellness.dart';
import 'package:flutter_test/flutter_test.dart';

WellnessTip _baseTip({
  String id = 'test_tip',
  WellnessCategory category = WellnessCategory.hydration,
  String primarySource = 'Fuente científica de prueba',
  String institution = 'Institución Oficial',
  String sourceUrl = 'https://doi.org/10.1000/test',
  DateTime? reviewedAt,
  String applicability = 'Adultos sanos; uso educativo.',
  bool isApproved = true,
  List<String> keyPoints = const <String>['Punto clave de prueba'],
}) {
  return WellnessTip(
    id: id,
    category: category,
    title: 'Título de prueba',
    summary: 'Resumen breve de prueba.',
    keyPoints: keyPoints,
    guidance: 'Explicación educativa de prueba.',
    primarySource: primarySource,
    institution: institution,
    sourceUrl: sourceUrl,
    reviewedAt: reviewedAt ?? DateTime(2026, 11, 30),
    applicability: applicability,
    isApproved: isApproved,
  );
}

void main() {
  group('WellnessCatalog — integridad y cobertura', () {
    test('contiene entre 12 y 15 consejos aprobados sin duplicados', () {
      final approved = WellnessCatalog.approvedTips();
      expect(approved.length, inInclusiveRange(12, 15));
      expect(approved.length, WellnessCatalog.rawEntries.length);

      final ids = approved.map((tip) => tip.id).toSet();
      expect(ids.length, approved.length);
    });

    test('cubre las seis categorías requeridas con al menos dos consejos', () {
      for (final category in WellnessCategory.values) {
        final items = WellnessCatalog.byCategory(category);
        expect(
          items.length,
          greaterThanOrEqualTo(2),
          reason: 'La categoría ${category.label} debe tener al menos 2 consejos',
        );
      }
    });

    test(
      'cada consejo cumple RF-11 (fuente, institución, URL HTTPS, fecha y aplicabilidad)',
      () {
        for (final tip in WellnessCatalog.approvedTips()) {
          expect(tip.hasApprovedSource, isTrue, reason: tip.id);
          expect(tip.primarySource.trim(), isNotEmpty, reason: tip.id);
          expect(tip.institution.trim(), isNotEmpty, reason: tip.id);
          expect(tip.applicability.trim(), isNotEmpty, reason: tip.id);
          expect(tip.keyPoints, isNotEmpty, reason: tip.id);
          expect(tip.reviewedAt.year, greaterThanOrEqualTo(2026), reason: tip.id);

          final uri = Uri.tryParse(tip.sourceUrl);
          expect(uri, isNotNull, reason: tip.id);
          expect(uri!.scheme, 'https', reason: tip.id);
          expect(uri.host, isNotEmpty, reason: tip.id);
          expect(
            uri.host.contains('vertexaisearch'),
            isFalse,
            reason: 'No usar URLs de redirección en ${tip.id}',
          );
        }
      },
    );
  });

  group('WellnessCatalog — exclusión de entradas sin fuente aprobada', () {
    test('excluye consejos no aprobados o con metadatos incompletos', () {
      final valid = _baseTip(id: 'valid_tip');
      final mixed = <WellnessTip>[
        valid,
        _baseTip(id: 'unapproved', isApproved: false),
        _baseTip(id: 'no_source', primarySource: '   '),
        _baseTip(id: 'no_institution', institution: ''),
        _baseTip(id: 'no_url', sourceUrl: ''),
        _baseTip(id: 'http_url', sourceUrl: 'http://example.com/study'),
        _baseTip(id: 'bad_url', sourceUrl: 'no-es-url'),
        _baseTip(id: 'no_applicability', applicability: ''),
        _baseTip(id: 'no_points', keyPoints: const <String>[]),
        _baseTip(id: 'old_date', reviewedAt: DateTime(2018, 1, 1)),
      ];

      final approved = WellnessCatalog.approvedTips(mixed);
      expect(approved.map((e) => e.id).toList(), <String>['valid_tip']);

      final byCat = WellnessCatalog.byCategory(
        WellnessCategory.hydration,
        entries: mixed,
      );
      expect(byCat.map((e) => e.id).toList(), <String>['valid_tip']);
    });

    test('featuredTipForDate devuelve null si no hay entradas aprobadas', () {
      final onlyInvalid = <WellnessTip>[
        _baseTip(id: 'draft', isApproved: false),
        _baseTip(id: 'missing_url', sourceUrl: ''),
      ];
      expect(
        WellnessCatalog.featuredTipForDate(
          clock: DateTime(2026, 11, 30),
          entries: onlyInvalid,
        ),
        isNull,
      );
    });
  });

  group('WellnessCatalog — selección determinista por fecha', () {
    test('devuelve el mismo consejo dentro del mismo día natural', () {
      final morning = WellnessCatalog.featuredTipForDate(
        clock: DateTime(2026, 11, 30, 0, 5),
      );
      final night = WellnessCatalog.featuredTipForDate(
        clock: DateTime(2026, 11, 30, 23, 55),
      );
      expect(morning, isNotNull);
      expect(night, isNotNull);
      expect(morning!.id, night!.id);
    });

    test('rota de forma determinista al avanzar días consecutivos', () {
      final total = WellnessCatalog.approvedTips().length;
      final seenIds = <String>{};

      for (var offset = 0; offset < total; offset++) {
        final day = DateTime(2026, 11, 1 + offset);
        final tip = WellnessCatalog.featuredTipForDate(clock: day);
        expect(tip, isNotNull);
        seenIds.add(tip!.id);
      }

      expect(seenIds.length, total);

      // El ciclo vuelve exactamente al mismo elemento después de `total` días.
      final first = WellnessCatalog.featuredTipForDate(
        clock: DateTime(2026, 11, 1),
      );
      final wrapped = WellnessCatalog.featuredTipForDate(
        clock: DateTime(2026, 11, 1 + total),
      );
      expect(wrapped!.id, first!.id);
    });

    test('funciona de forma estable incluso en fechas previas a 2026', () {
      final tipA = WellnessCatalog.featuredTipForDate(
        clock: DateTime(2025, 12, 31),
      );
      final tipB = WellnessCatalog.featuredTipForDate(
        clock: DateTime(2026, 1, 1),
      );
      expect(tipA, isNotNull);
      expect(tipB, isNotNull);
      expect(tipA!.id, isNot(tipB!.id));
    });
  });
}
