import 'package:material_ui/material_ui.dart';

enum AppSnackBarType { success, error, info }

class AppSnackBar {
  AppSnackBar._();

  static void show(
    BuildContext context, {
    required String message,
    AppSnackBarType type = AppSnackBarType.info,
  }) {
    final cs = Theme.of(context).colorScheme;

    final (background, foreground, icon) = switch (type) {
      AppSnackBarType.success => (
        cs.primaryContainer,
        cs.onPrimaryContainer,
        Icons.check_circle_outline,
      ),
      AppSnackBarType.error => (
        cs.errorContainer,
        cs.onErrorContainer,
        Icons.error_outline,
      ),
      AppSnackBarType.info => (
        cs.inverseSurface,
        cs.onInverseSurface,
        Icons.info_outline,
      ),
    };

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: background,
          content: Row(
            children: [
              Icon(icon, color: foreground),
              const SizedBox(width: 12),
              Expanded(
                child: Text(message, style: TextStyle(color: foreground)),
              ),
            ],
          ),
        ),
      );
  }
}
