import 'package:management_app/import_bindings.dart';

/// Text field used across the app.
///
/// ```dart
/// WordField(controller: c, label: 'Username')
/// WordField.password(controller: c)
/// WordField.number(controller: c, label: 'Sale Limit')
/// ```
class WordField extends StatefulWidget {
  const WordField({
    required this.controller,
    this.label,
    this.hintText,
    this.requiredLabel = false,
    this.enabled = true,
    this.readOnly = false,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction,
    this.textDirection,
    this.textAlign = TextAlign.start,
    this.autofocus = false,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.obscureText = false,
    this.showPasswordToggle = false,
    this.onChanged,
    this.onTap,
    this.onEditingComplete,
    this.onFieldSubmitted,
    this.validator,
    this.inputFormatters,
    this.autovalidateMode,
    this.prefixIcon,
    this.suffixIcon,
    this.contentPadding,
    this.fillColor,
    this.hintStyle,
    this.showBorder = false,
    this.borderRadius,
    this.errorText,
    this.focusNode,
    this.autofillHints,
    super.key,
  });

  /// Password with eye toggle.
  factory WordField.password({
    required TextEditingController controller,
    String? label = 'Password',
    String? hintText = 'Enter password',
    bool requiredLabel = false,
    bool enabled = true,
    TextInputAction? textInputAction,
    ValueChanged<String>? onFieldSubmitted,
    String? Function(String?)? validator,
    AutovalidateMode? autovalidateMode,
    ValueChanged<String>? onChanged,
    String? errorText,
    FocusNode? focusNode,
    Key? key,
  }) {
    return WordField(
      key: key,
      controller: controller,
      label: label,
      hintText: hintText,
      requiredLabel: requiredLabel,
      enabled: enabled,
      onChanged: onChanged,
      errorText: errorText,
      focusNode: focusNode,
      obscureText: true,
      showPasswordToggle: true,
      maxLength: 64,
      autofillHints: const [AutofillHints.password],
      keyboardType: TextInputType.visiblePassword,
      textInputAction: textInputAction,
      onFieldSubmitted: onFieldSubmitted,
      validator: validator,
      autovalidateMode: autovalidateMode,
      prefixIcon: const Icon(Icons.lock_outline_rounded),
    );
  }

  /// Digits only: count, price, sale limit, DC, number.
  factory WordField.number({
    required TextEditingController controller,
    String? label,
    String? hintText,
    bool requiredLabel = false,
    bool enabled = true,
    bool readOnly = false,
    int? maxLength,
    TextAlign textAlign = TextAlign.start,
    TextInputAction? textInputAction,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onFieldSubmitted,
    String? Function(String?)? validator,
    AutovalidateMode? autovalidateMode,
    Widget? prefixIcon,
    String? errorText,
    FocusNode? focusNode,
    EdgeInsetsGeometry? contentPadding,
    Color? fillColor,
    Key? key,
  }) {
    return WordField(
      key: key,
      controller: controller,
      label: label,
      hintText: hintText,
      requiredLabel: requiredLabel,
      enabled: enabled,
      readOnly: readOnly,
      errorText: errorText,
      focusNode: focusNode,
      contentPadding: contentPadding,
      fillColor: fillColor,
      maxLength: maxLength,
      textAlign: textAlign,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      textInputAction: textInputAction,
      onChanged: onChanged,
      onFieldSubmitted: onFieldSubmitted,
      validator: validator,
      autovalidateMode: autovalidateMode,
      prefixIcon: prefixIcon,
    );
  } 

    /// Money with up to 2 decimals: ticket price (7.50).
  factory WordField.decimal({
    required TextEditingController controller,
    String? label,
    String? hintText,
    bool requiredLabel = false,
    bool enabled = true,
    bool readOnly = false,
    int? maxLength,
    TextAlign textAlign = TextAlign.start,
    TextInputAction? textInputAction,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onFieldSubmitted,
    String? Function(String?)? validator,
    AutovalidateMode? autovalidateMode,
    Widget? prefixIcon,
    String? errorText,
    FocusNode? focusNode,
    EdgeInsetsGeometry? contentPadding,
    Color? fillColor,
    Key? key,
  }) {
    return WordField(
      key: key,
      controller: controller,
      label: label,
      hintText: hintText,
      requiredLabel: requiredLabel,
      enabled: enabled,
      readOnly: readOnly,
      errorText: errorText,
      focusNode: focusNode,
      contentPadding: contentPadding,
      fillColor: fillColor,
      maxLength: maxLength,
      textAlign: textAlign,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [AppFormatters.decimal],
      textInputAction: textInputAction,
      onChanged: onChanged,
      onFieldSubmitted: onFieldSubmitted,
      validator: validator,
      autovalidateMode: autovalidateMode,
      prefixIcon: prefixIcon,
    );
  }

  final TextEditingController controller;

  /// Small uppercase label above the field.
  final String? label;
  final String? hintText;
  final bool requiredLabel;

  final bool enabled;
  final bool readOnly;

  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final TextInputAction? textInputAction;

  final TextDirection? textDirection;
  final TextAlign textAlign;

  final bool autofocus;

  final int? maxLines;
  final int? minLines;
  final int? maxLength;

  final bool obscureText;

  /// Shows an eye icon to show / hide the password.
  final bool showPasswordToggle;

  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final VoidCallback? onEditingComplete;
  final ValueChanged<String>? onFieldSubmitted;

  final String? Function(String?)? validator;
  final List<TextInputFormatter>? inputFormatters;
  final AutovalidateMode? autovalidateMode;

  final Widget? prefixIcon;
  final Widget? suffixIcon;

  final EdgeInsetsGeometry? contentPadding;

  /// Background color. Default: AppColors.inputFill.
  final Color? fillColor;

  /// Custom hint text style.
  final TextStyle? hintStyle;

  /// Show a light border when not focused (design default: no border).
  final bool showBorder;

  /// Custom border radius. Default: AppStyles.radiusInput.
  final double? borderRadius;

  /// Red message below the field (state-based validation, no Form needed).
  final String? errorText;

  final FocusNode? focusNode;

  final Iterable<String>? autofillHints;

  @override
  State<WordField> createState() => _WordFieldState();
}

class _WordFieldState extends State<WordField> {
  late bool _obscured = widget.obscureText;

  @override
  void didUpdateWidget(covariant WordField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.obscureText != widget.obscureText) _obscured = widget.obscureText;
  }

  OutlineInputBorder _border({Color? color, double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(widget.borderRadius ?? AppStyles.radiusInput.r),
      borderSide: BorderSide(
        color: color ?? (widget.showBorder ? AppColors.borderNeutral : AppColors.transparent),
        width: width,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = widget;

    final suffix = w.showPasswordToggle
        ? IconButton(
            splashRadius: 20,
            icon: Icon(
              _obscured ? Icons.visibility_outlined : Icons.visibility_off_outlined,
              size: 20.r,
            ),
            onPressed: () => setState(() => _obscured = !_obscured),
          )
        : w.suffixIcon;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (w.label?.isNotEmpty ?? false) ...[
          Row(
            children: [
              Text(w.label!.toUpperCase(), style: AppStyles.text11Px.w700.secondary.caps),
              if (w.requiredLabel) ...[
                AppStyles.spacing4.horizontalSpace,
                Text('*', style: AppStyles.text11Px.w700.danger),
              ],
            ],
          ),
          AppStyles.spacing6.verticalSpace,
        ],
        TextFormField(
          controller: w.controller,
          focusNode: w.focusNode,
          enabled: w.enabled,
          readOnly: w.readOnly,
          keyboardType: w.keyboardType,
          textCapitalization: w.textCapitalization,
          textInputAction: w.textInputAction,
          textDirection: w.textDirection,
          textAlign: w.textAlign,
          autofocus: w.autofocus,
          maxLines: w.obscureText ? 1 : w.maxLines,
          minLines: w.minLines,
          maxLength: w.maxLength,
          obscureText: _obscured,
          enableSuggestions: !w.obscureText,
          autocorrect: !w.obscureText,
          enableIMEPersonalizedLearning: !w.obscureText,
          autofillHints: w.autofillHints,
          onChanged: w.onChanged,
          onTap: w.onTap,
          onEditingComplete: w.onEditingComplete,
          onFieldSubmitted: w.onFieldSubmitted,
          validator: w.validator,
          inputFormatters: w.inputFormatters,
          autovalidateMode: w.autovalidateMode,
          style: AppStyles.text14Px.w500.kcolor(AppColors.textBody),
          cursorColor: AppColors.primary,
          decoration: InputDecoration(
            hintText: w.hintText,
            errorText: w.errorText,
            hintStyle: w.hintStyle ?? AppStyles.text14Px.w400.secondary,
            prefixIcon: w.prefixIcon,
            suffixIcon: suffix,
            prefixIconColor: AppColors.textSecondary,
            suffixIconColor: AppColors.textSecondary,
            counterText: '', // hide "0/10" under the field
            filled: true,
            fillColor: w.enabled
                ? (w.fillColor ?? AppColors.inputFill)
                : AppColors.disabledButton.withValues(alpha: 0.4),
            isDense: true,
            contentPadding: w.contentPadding ??
                EdgeInsets.symmetric(
                  horizontal: AppStyles.spacing14.w,
                  vertical: AppStyles.spacing14.h,
                ),
            border: _border(),
            enabledBorder: _border(),
            disabledBorder: _border(),
            focusedBorder: _border(color: AppColors.primary, width: 1.5),
            errorBorder: _border(color: AppColors.danger),
            focusedErrorBorder: _border(color: AppColors.danger, width: 1.5),
            errorStyle: AppStyles.text12Px.w400.danger,
          ),
        ),
      ],
    );
  }
}

/// Shared input formatters.
abstract final class AppFormatters {
  /// 0-9 and one dot, max 2 decimals: "7", "7.", "7.5", "7.50".
  static final decimal = FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}'));
}