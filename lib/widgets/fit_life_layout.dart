import 'package:material_ui/material_ui.dart';

/// Mantiene el contenido legible en pantallas anchas sin alterar el scroll.
class PageWidth extends StatelessWidget {
  const PageWidth({super.key, this.maxWidth = 640, required this.child});

  final double maxWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: SizedBox(width: double.infinity, child: child),
    ),
  );
}

/// Dos campos o acciones que se apilan al faltar ancho o aumentar el texto.
class AdaptivePair extends StatelessWidget {
  const AdaptivePair({super.key, required this.first, required this.second});

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      if (constraints.maxWidth < 320 ||
          MediaQuery.textScalerOf(context).scale(16) > 20) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [first, const SizedBox(height: 12), second],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: first),
          const SizedBox(width: 12),
          Expanded(child: second),
        ],
      );
    },
  );
}

class FitLifeMark extends StatelessWidget {
  const FitLifeMark({super.key, this.symbol = false});

  final bool symbol;

  @override
  Widget build(BuildContext context) {
    final variant = Theme.of(context).brightness == Brightness.dark
        ? 'dark'
        : 'light';
    final mark = symbol ? 'symbol' : 'logo_horizontal';
    return Image.asset(
      'assets/branding/fitlife_${mark}_$variant.png',
      width: symbol ? 32 : 112,
      height: symbol ? 32 : 40,
      fit: BoxFit.contain,
      semanticLabel: 'FitLife',
    );
  }
}

/// Separa un fallo de actualización de un conjunto de datos vacío.
class LoadNotice extends StatelessWidget {
  const LoadNotice({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: theme.colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 20,
                  color: theme.colorScheme.onErrorContainer,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    message,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onErrorContainer,
                    ),
                  ),
                ),
              ],
            ),
            if (onRetry != null)
              TextButton(onPressed: onRetry, child: const Text('Recargar')),
          ],
        ),
      ),
    );
  }
}

/// Indicador de carga centrado con etiqueta semántica accesible.
class LoadingNotice extends StatelessWidget {
  const LoadingNotice({super.key, this.label = 'Cargando datos'});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      liveRegion: true,
      child: const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: CircularProgressIndicator(),
        ),
      ),
    );
  }
}
