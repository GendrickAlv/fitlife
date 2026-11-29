import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/catalog_exercise.dart';

/// Lee la biblioteca de ejercicios incluida en la app (sin red ni SQLite).
///
/// El catálogo es de solo lectura y se versiona con la app. Los datos del
/// usuario (rutinas, ejercicios propios) siguen en SQLite y nunca se escriben
/// en estos JSON.
class ExerciseCatalogRepository {
  /// Crea el repositorio. [bundle] permite inyectar assets en pruebas.
  ExerciseCatalogRepository({AssetBundle? bundle})
    : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;

  static const catalogAsset = 'assets/exercises/catalog.json';
  static const templatesAsset = 'assets/exercises/templates.json';
  static const manifestAsset = 'assets/exercises/media_manifest.json';

  /// Carga catálogo, plantillas y manifiesto de medios.
  ///
  /// Si el manifiesto falta, el catálogo funciona sin demostraciones.
  Future<ExerciseCatalog> load() async {
    final catalog = await _json(catalogAsset);
    final templates = await _json(templatesAsset);
    Map<String, Object?>? manifest;
    try {
      manifest = await _json(manifestAsset);
    } catch (_) {
      manifest = null;
    }
    return ExerciseCatalog.fromJson(
      catalog: catalog,
      templates: templates,
      manifest: manifest,
    );
  }

  Future<Map<String, Object?>> _json(String key) async {
    final raw = await _bundle.loadString(key);
    return (jsonDecode(raw) as Map).cast<String, Object?>();
  }
}
