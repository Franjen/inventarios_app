import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_radii.dart';

/// Campo de texto reutilizable basado en el diseño de Figma.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.controller,
    this.validator,
    this.helper,
    this.error,
    this.obscure = false,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.suffixIcon,
    this.enabled = true,
  });

  final String label;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final String? helper;
  final String? error;
  final bool obscure;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final Widget? suffixIcon;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final text = theme.textTheme;

    return FormField<String>(
      initialValue: controller?.text ?? '',
      validator: validator,
      enabled: enabled,
      builder: (field) {
        final mensajeError = error ?? field.errorText;
        final tieneError = mensajeError != null;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              constraints: const BoxConstraints(minHeight: 56),
              padding: const EdgeInsets.only(
                left: 16,
                right: 8,
                top: 6,
                bottom: 6,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Radii.xs),
                border: Border.all(
                  color: tieneError ? colors.error : colors.outline,
                  width: tieneError ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          label,
                          style: text.labelSmall?.copyWith(
                            color: tieneError
                                ? colors.error
                                : colors.onSurfaceVariant,
                          ),
                        ),
                        TextField(
                          controller: controller,
                          enabled: enabled,
                          obscureText: obscure,
                          keyboardType: keyboardType,
                          textInputAction: textInputAction,
                          style: text.bodyLarge,
                          onChanged: (value) {
                            field.didChange(value);
                            onChanged?.call(value);
                          },
                          decoration: InputDecoration(
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            disabledBorder: InputBorder.none,
                            filled: false,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ?suffixIcon,
                ],
              ),
            ),
            if (mensajeError != null || helper != null)
              Padding(
                padding: const EdgeInsets.only(left: 16, right: 16, top: 4),
                child: Text(
                  mensajeError ?? helper!,
                  style: text.bodySmall?.copyWith(
                    color: tieneError ? colors.error : colors.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
