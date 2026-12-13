import 'package:material_ui/material_ui.dart';

enum AppButtonStyle { filled, tonal, outlined, text }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.style = AppButtonStyle.filled,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonStyle style;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: 8)],
        Text(label),
      ],
    );

    return switch (style) {
      AppButtonStyle.filled => FilledButton(onPressed: onPressed, child: child),
      AppButtonStyle.tonal => FilledButton.tonal(
        onPressed: onPressed,
        child: child,
      ),
      AppButtonStyle.outlined => OutlinedButton(
        onPressed: onPressed,
        child: child,
      ),
      AppButtonStyle.text => TextButton(onPressed: onPressed, child: child),
    };
  }
}
