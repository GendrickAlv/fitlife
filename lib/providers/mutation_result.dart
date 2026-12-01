/// Resultado de una escritura (agregar, editar o eliminar) en un provider.
enum MutationResult {
  /// La escritura se confirmó y la lista en memoria ya está actualizada.
  saved,

  /// Se guardó, pero no se pudo volver a leer la lista.
  /// Hay que llamar a `load()` y NO repetir la operación.
  savedButStale,

  /// La escritura falló. No se confirmó ningún cambio.
  failed;

  /// `true` si el cambio quedó guardado (aunque la lista esté vieja).
  bool get wasSaved => this != MutationResult.failed;
}

/// Lo que devuelve [runMutation].
class MutationOutcome<T> {
  const MutationOutcome(this.result, {this.data, this.error});

  final MutationResult result;
  final T? data;
  final String? error;
}

/// Ejecuta [write] y después [reload], cada uno en su propio try/catch.
Future<MutationOutcome<T>> runMutation<T>({
  required Future<void> Function() write,
  required Future<T> Function() reload,
}) async {
  try {
    await write();
  } catch (e) {
    return MutationOutcome<T>(
      MutationResult.failed,
      error: 'No se pudo guardar. No se hizo ningún cambio: $e',
    );
  }
  try {
    final data = await reload();
    return MutationOutcome<T>(MutationResult.saved, data: data);
  } catch (e) {
    return MutationOutcome<T>(
      MutationResult.savedButStale,
      error:
          'El cambio se guardó, pero no se pudo actualizar la lista. '
          'Recárgala para verlo y no lo repitas: $e',
    );
  }
}
