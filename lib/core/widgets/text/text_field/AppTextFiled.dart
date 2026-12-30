import 'package:flutter/material.dart';

import '../../../constants/app_colors.dart';
import '../../../constants/app_fonts.dart';
import '../../../util/screen_size.dart';
import '../app_text.dart';

class AppTextField extends StatefulWidget {
  final String? label;
  final String? label2;
  final String? hintText;
  final TextEditingController? controller;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final bool obscureText;
  final FormFieldValidator<String>? validator;
  final FocusNode? focusNode;
  final VoidCallback? suffixIconOnTap;
  final VoidCallback? onSuffixIconTap;
  final Color? borderColor;
  final Color? focusedErrorBorderColor;
  final TextInputType? keyboardType;
  final bool enabled;
  final VoidCallback? label2OnClick;
  final Color? fillColor;
  final Color? inputTextColor;
  final Color? hintTextColor;
  final double elevation;
  final Color? shadowColor;
  final BorderRadius? customBorderRadius;
  final bool isHintTextInMiddle;
  final Widget? suffixWidget;

  /// When set, shows a show/hide eye icon that calls this on tap
  /// (pair it with [obscureText]).
  final VoidCallback? onToggleObscure;
  final TextCapitalization textCapitalization;

  /// Keyboard button: "next" jumps to the field below, "done" closes it.
  final TextInputAction? textInputAction;

  /// The keyboard's "done" was tapped, e.g. to send the form.
  final VoidCallback? onSubmitted;

  /// What the phone may fill in here, e.g. a saved email or password.
  final Iterable<String>? autofillHints;

  /// Widget shown at the right of the label row (e.g. "Forgot password?").
  final Widget? trailingLabelWidget;

  const AppTextField({
    super.key,
    this.label,
    this.label2,
    this.label2OnClick,
    this.hintText,
    this.controller,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.validator,
    this.focusNode,
    this.suffixIconOnTap,
    this.onSuffixIconTap,
    this.borderColor,
    this.focusedErrorBorderColor,
    this.keyboardType,
    this.enabled = true,
    this.fillColor,
    this.inputTextColor,
    this.hintTextColor,
    this.elevation = 0,
    this.shadowColor,
    this.customBorderRadius,
    this.isHintTextInMiddle = false,
    this.suffixWidget,
    this.onToggleObscure,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction,
    this.onSubmitted,
    this.autofillHints,
    this.trailingLabelWidget,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late FocusNode _effectiveFocusNode;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _effectiveFocusNode = widget.focusNode ?? FocusNode();
    _effectiveFocusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    setState(() => _isFocused = _effectiveFocusNode.hasFocus);
  }

  @override
  void dispose() {
    _effectiveFocusNode.removeListener(_onFocusChange);
    if (widget.focusNode == null) _effectiveFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final effectiveSuffixTap = widget.suffixIconOnTap ?? widget.onSuffixIconTap;

    // All sizing via ScreenSize extension — clamped for tablets
    final double inputFontSize = context.sp(16);
    final double iconSize = context.sp(20);
    final double borderRadiusValue = context.w(14);
    final double verticalPadding = context.h(14);
    final double horizontalPadding = context.w(16);
    final double spacing = context.h(8);

    final BorderRadius effectiveBorderRadius =
        widget.customBorderRadius ?? BorderRadius.circular(borderRadiusValue);

    final Color activeBorderColor = _isFocused
        ? (widget.focusedErrorBorderColor ?? colors.primary)
        : (widget.borderColor ?? colors.outline);

    final borderSide = BorderSide(
      color: activeBorderColor,
      width: _isFocused ? 1.5 : 1.0,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            // A taller link there grows upwards, away from the field.
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              AppText(
                data: widget.label!,
                fontWeight: FontWeight.w600,
                color: _isFocused
                    ? (widget.focusedErrorBorderColor ?? colors.primary)
                    : AppColors.inputLabel,
                fontSize: 14,
              ),
              if (widget.label2 != null)
                GestureDetector(
                  onTap: widget.label2OnClick,
                  child: AppText(
                    data: widget.label2!,
                    fontWeight: FontWeight.w600,
                    color: colors.primary,
                    fontSize: 14,
                  ),
                ),
              ?widget.trailingLabelWidget,
            ],
          ),
          SizedBox(height: spacing),
        ],

        Material(
          elevation: widget.elevation,
          shadowColor: widget.shadowColor ?? Colors.black,
          borderRadius: effectiveBorderRadius,
          color: Colors.transparent,
          child: TextFormField(
            controller: widget.controller,
            obscureText: widget.obscureText,
            validator: widget.validator,
            focusNode: _effectiveFocusNode,
            keyboardType: widget.keyboardType,
            textCapitalization: widget.textCapitalization,
            textInputAction: widget.textInputAction,
            autofillHints: widget.autofillHints,
            onFieldSubmitted: widget.onSubmitted == null
                ? null
                : (_) => widget.onSubmitted!(),
            enabled: widget.enabled,
            textAlign: widget.isHintTextInMiddle
                ? TextAlign.center
                : TextAlign.start,
            style: TextStyle(
              fontFamily: AppFonts.body,
              color: widget.inputTextColor ?? AppColors.inputText,
              fontSize: inputFontSize,
            ),
            decoration: InputDecoration(
              hintText: widget.hintText,
              hintStyle: TextStyle(
                fontFamily: AppFonts.body,
                color: widget.hintTextColor ?? AppColors.inputHint,
                fontSize: inputFontSize,
                fontWeight: FontWeight.w400,
              ),
              filled: true,
              fillColor: widget.enabled
                  ? (widget.fillColor ?? AppColors.inputFill)
                  : AppColors.neutralFill,
              prefixIcon: widget.prefixIcon != null
                  ? Icon(
                      widget.prefixIcon,
                      color: _isFocused
                          ? (widget.focusedErrorBorderColor ?? colors.primary)
                          : AppColors.inputIcon,
                      size: iconSize,
                    )
                  : null,
              suffixIcon:
                  widget.suffixWidget ??
                  (widget.onToggleObscure != null
                      // "Next" on the keyboard goes to the next field, not to
                      // this button.
                      ? Focus(
                          canRequestFocus: false,
                          descendantsAreTraversable: false,
                          child: IconButton(
                            onPressed: widget.onToggleObscure,
                            icon: Icon(
                              widget.obscureText
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              size: iconSize,
                              color: AppColors.inputIcon,
                            ),
                          ),
                        )
                      : null) ??
                  (widget.suffixIcon != null
                      ? GestureDetector(
                          onTap: effectiveSuffixTap,
                          child: Icon(
                            widget.suffixIcon,
                            color: AppColors.inputIcon,
                            size: iconSize,
                          ),
                        )
                      : null),
              contentPadding: EdgeInsets.symmetric(
                vertical: verticalPadding,
                horizontal: horizontalPadding,
              ),
              border: OutlineInputBorder(
                borderRadius: effectiveBorderRadius,
                borderSide: borderSide,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: effectiveBorderRadius,
                borderSide: borderSide,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: effectiveBorderRadius,
                borderSide: borderSide,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
