import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:palvo/core/theme/app_palette.dart';
import 'package:palvo/core/widgets/field_styles.dart';
import 'package:palvo/core/widgets/focus_glow.dart';

/// Labelled text field: 1.5px border, optional leading icon, indigo focus
/// glow, and the error under the field with an icon.
class CustomTextFormField extends StatefulWidget {
  final String label;
  final String hintText;
  final TextInputType keyboardType;
  final bool obscureText;
  final String? Function(String?)? validator;
  final TextEditingController? controller;
  final Widget? suffixIcon;
  final IconData? prefixIcon;
  final List<TextInputFormatter>? inputFormatters;
  final TextStyle? style;
  final bool autocorrect;
  final bool isPassword;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final TextCapitalization textCapitalization;

  /// An error from outside the validator, e.g. "Wrong password" from the
  /// API. Shown the same way as a validation error.
  final String? errorText;

  /// Muted text under the field when there's no error.
  final String? helperText;

  /// Replaces [helperText] with a custom line, e.g. a rule that turns mint.
  final Widget? helper;

  const CustomTextFormField({
    super.key,
    required this.label,
    required this.hintText,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.controller,
    this.suffixIcon,
    this.prefixIcon,
    this.inputFormatters,
    this.style,
    this.autocorrect = true,
    this.isPassword = false,
    this.textInputAction,
    this.autofillHints,
    this.onChanged,
    this.onFieldSubmitted,
    this.textCapitalization = TextCapitalization.none,
    this.errorText,
    this.helperText,
    this.helper,
  });

  @override
  State<CustomTextFormField> createState() => _CustomTextFormFieldState();
}

class _CustomTextFormFieldState extends State<CustomTextFormField> {
  late bool _obscured = widget.isPassword || widget.obscureText;

  /// The last validator result, drawn under the glow rather than inside
  /// the field so the focus ring only wraps the input.
  String? _validationError;

  String? _validate(String? value) {
    final error = widget.validator?.call(value);
    if (error != _validationError) {
      // Validation can run during build; update after the frame.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _validationError = error);
      });
    }
    return error;
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final autocorrect = widget.autocorrect && !widget.isPassword;
    final error = widget.errorText ?? _validationError;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(widget.label),
        FocusGlow(
          error: error != null,
          child: TextFormField(
            controller: widget.controller,
            keyboardType: widget.isPassword
                ? TextInputType.visiblePassword
                : widget.keyboardType,
            obscureText: _obscured,
            validator: widget.validator == null ? null : _validate,
            textInputAction: widget.textInputAction,
            autofillHints: widget.autofillHints,
            textCapitalization: widget.textCapitalization,
            onChanged: (value) {
              if (_validationError != null) {
                setState(() => _validationError = null);
              }
              widget.onChanged?.call(value);
            },
            onFieldSubmitted: widget.onFieldSubmitted,
            onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
            inputFormatters: widget.inputFormatters,
            style: TextStyle(
              fontSize: 15,
              color: palette.textPrimary,
            ).merge(widget.style),
            autocorrect: autocorrect,
            enableSuggestions: autocorrect,
            decoration: filledInputDecoration(
              context,
              hint: widget.hintText,
              prefixIcon: widget.prefixIcon == null
                  ? null
                  : Icon(widget.prefixIcon, size: 18, color: palette.textMuted),
              suffixIcon: widget.isPassword
                  ? IconButton(
                      tooltip: _obscured ? 'Show password' : 'Hide password',
                      icon: Icon(
                        _obscured ? LucideIcons.eye : LucideIcons.eyeOff,
                        size: 18,
                        color: palette.textMuted,
                      ),
                      onPressed: () => setState(() => _obscured = !_obscured),
                    )
                  : widget.suffixIcon,
              // Red border without the built-in error text; it's drawn below.
              forceError: error != null,
            ),
          ),
        ),
        if (error != null)
          FieldMessage.error(error)
        else if (widget.helper != null)
          Padding(padding: const EdgeInsets.only(top: 8), child: widget.helper!)
        else if (widget.helperText != null)
          FieldMessage(widget.helperText!),
      ],
    );
  }
}
