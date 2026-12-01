import 'package:material_ui/material_ui.dart';

import 'wellness_category.dart';

/// Consejo educativo de bienestar con trazabilidad científica (RF-11).
@immutable
class WellnessTip {
  const WellnessTip({
    required this.id,
    required this.category,
    required this.title,
    required this.summary,
    required this.keyPoints,
    required this.guidance,
    required this.primarySource,
    required this.institution,
    required this.sourceUrl,
    required this.reviewedAt,
    required this.applicability,
    this.isApproved = true,
  });

  final String id;
  final WellnessCategory category;
  final String title;
  final String summary;
  final List<String> keyPoints;
  final String guidance;
  final String primarySource;
  final String institution;
  final String sourceUrl;
  final DateTime reviewedAt;
  final String applicability;
  final bool isApproved;

  /// Verifica que la entrada sea aprobada y tenga todos los campos RF-11 válidos.
  bool get hasApprovedSource {
    if (!isApproved) return false;
    if (id.trim().isEmpty ||
        title.trim().isEmpty ||
        summary.trim().isEmpty ||
        guidance.trim().isEmpty ||
        keyPoints.isEmpty ||
        keyPoints.any((point) => point.trim().isEmpty)) {
      return false;
    }
    if (primarySource.trim().isEmpty ||
        institution.trim().isEmpty ||
        applicability.trim().isEmpty) {
      return false;
    }
    if (reviewedAt.year < 2020) return false;
    final uri = Uri.tryParse(sourceUrl.trim());
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      return false;
    }
    return true;
  }

  /// Fecha de consulta/revisión legible en español sin requerir locale global.
  String get formattedReviewedDate {
    const months = <String>[
      'ene',
      'feb',
      'mar',
      'abr',
      'may',
      'jun',
      'jul',
      'ago',
      'sep',
      'oct',
      'nov',
      'dic',
    ];
    return '${reviewedAt.day} ${months[reviewedAt.month - 1]} ${reviewedAt.year}';
  }
}
