import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nekopaws/core/theme/app_colors.dart';

// ============================================================
// NekoButton — Reusable button with 3 variants
// primary: solid orange background (main CTA)
// secondary: outlined accent-brown (secondary actions)
// text: text-only (tertiary actions)
// ============================================================

enum NekoButtonVariant { primary, secondary, text }

class NekoButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final NekoButtonVariant variant;
  final Widget? icon;
  final bool isLoading;
  final double? width;
  final EdgeInsets? padding;

  const NekoButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = NekoButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.width,
    this.padding,
  });

  const NekoButton.primary({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.isLoading = false,
    this.width,
    this.padding,
  }) : variant = NekoButtonVariant.primary;

  const NekoButton.secondary({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.isLoading = false,
    this.width,
    this.padding,
  }) : variant = NekoButtonVariant.secondary;

  const NekoButton.text({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.isLoading = false,
    this.width,
    this.padding,
  }) : variant = NekoButtonVariant.text;

  @override
  Widget build(BuildContext context) {
    final effectivePadding = padding ??
        const EdgeInsets.symmetric(horizontal: 24, vertical: 16);

    Widget child = isLoading
        ? SizedBox(
            height: 22,
            width: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: variant == NekoButtonVariant.primary
                  ? Colors.white
                  : AppColors.primary,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                icon!,
                const SizedBox(width: 8),
              ],
              Text(
                label,
                style: GoogleFonts.hankenGrotesk(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: _textColor,
                  letterSpacing: 0.1,
                ),
              ),
            ],
          );

    Widget button;
    switch (variant) {
      case NekoButtonVariant.primary:
        button = ElevatedButton(
          onPressed: isLoading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.onPrimary,
            disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.5),
            shape: const StadiumBorder(),
            padding: effectivePadding,
            elevation: 0,
            minimumSize: Size(width ?? double.infinity, 56),
          ),
          child: child,
        );
        break;

      case NekoButtonVariant.secondary:
        button = OutlinedButton(
          onPressed: isLoading ? null : onPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.accentBrown,
            side: const BorderSide(color: AppColors.accentBrown, width: 1.5),
            shape: const StadiumBorder(),
            padding: effectivePadding,
            minimumSize: Size(width ?? double.infinity, 56),
          ),
          child: child,
        );
        break;

      case NekoButtonVariant.text:
        button = TextButton(
          onPressed: isLoading ? null : onPressed,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.primary,
            padding: effectivePadding,
          ),
          child: child,
        );
        break;
    }

    if (width != null) {
      return SizedBox(width: width, child: button);
    }
    return button;
  }

  Color get _textColor {
    switch (variant) {
      case NekoButtonVariant.primary:
        return AppColors.onPrimary;
      case NekoButtonVariant.secondary:
        return AppColors.accentBrown;
      case NekoButtonVariant.text:
        return AppColors.primary;
    }
  }
}
