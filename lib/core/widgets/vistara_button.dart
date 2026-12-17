import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';

enum VistaraButtonVariant {
  /// Tombol aksi utama — Travel Sky Blue (#0284C7), teks putih.
  primary,

  /// Tombol aksi sekunder lembut — Soft Sky (#E0F2FE), teks biru tua.
  secondary,

  /// Tombol netral ber-border tipis — putih, teks gelap.
  outline,

  /// Tombol teks minimalis tanpa latar.
  ghost,

  /// Tombol putih kontras tinggi untuk ditaruh di atas latar biru brand.
  onBrand,
}

enum VistaraButtonSize {
  sm(height: 38, horizontalPadding: 16, fontSize: 13, iconSize: 16),
  md(height: 46, horizontalPadding: 22, fontSize: 14, iconSize: 18),
  lg(height: 52, horizontalPadding: 26, fontSize: 15, iconSize: 19);

  const VistaraButtonSize({
    required this.height,
    required this.horizontalPadding,
    required this.fontSize,
    required this.iconSize,
  });

  final double height;
  final double horizontalPadding;
  final double fontSize;
  final double iconSize;
}

/// Komponen tombol terpusat Vistara untuk memastikan tinggi, tipografi, radius,
/// dan state hover/disabled 100% konsisten di seluruh halaman.
class VistaraButton extends StatelessWidget {
  const VistaraButton({
    required this.label,
    required this.onPressed,
    this.variant = VistaraButtonVariant.primary,
    this.size = VistaraButtonSize.md,
    this.icon,
    this.trailingIcon = true,
    this.expanded = false,
    this.loading = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final VistaraButtonVariant variant;
  final VistaraButtonSize size;
  final IconData? icon;
  final bool trailingIcon;
  final bool expanded;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final effectiveOnPressed = loading ? null : onPressed;

    final (bg, fg, border) = switch (variant) {
      VistaraButtonVariant.primary => (
        AppColors.primary,
        Colors.white,
        BorderSide.none,
      ),
      VistaraButtonVariant.secondary => (
        AppColors.primarySoft,
        AppColors.primaryDark,
        BorderSide(color: AppColors.primary.withValues(alpha: 0.25)),
      ),
      VistaraButtonVariant.outline => (
        AppColors.surface,
        AppColors.textPrimary,
        const BorderSide(color: AppColors.border),
      ),
      VistaraButtonVariant.ghost => (
        Colors.transparent,
        AppColors.textSecondary,
        BorderSide.none,
      ),
      VistaraButtonVariant.onBrand => (
        Colors.white,
        AppColors.primaryDark,
        BorderSide.none,
      ),
    };

    final child = loading
        ? SizedBox(
            width: size.iconSize,
            height: size.iconSize,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(fg),
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null && !trailingIcon) ...[
                Icon(icon, size: size.iconSize),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamily,
                    fontFamilyFallback: AppTypography.fontFallback,
                    fontSize: size.fontSize,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.1,
                  ),
                ),
              ),
              if (icon != null && trailingIcon) ...[
                const SizedBox(width: 8),
                Icon(icon, size: size.iconSize),
              ],
            ],
          );

    final buttonStyle = ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return variant == VistaraButtonVariant.ghost
              ? Colors.transparent
              : AppColors.surfaceSubtle;
        }
        if (states.contains(WidgetState.hovered)) {
          return switch (variant) {
            VistaraButtonVariant.primary => AppColors.primaryDark,
            VistaraButtonVariant.secondary => AppColors.primary.withValues(
              alpha: 0.16,
            ),
            VistaraButtonVariant.outline => AppColors.surfaceSubtle,
            VistaraButtonVariant.ghost => AppColors.surfaceSubtle,
            VistaraButtonVariant.onBrand => AppColors.primarySoft,
          };
        }
        return bg;
      }),
      foregroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return AppColors.textMuted;
        }
        return fg;
      }),
      overlayColor: WidgetStateProperty.all(
        fg.withValues(alpha: 0.08),
      ),
      elevation: const WidgetStatePropertyAll(0),
      minimumSize: WidgetStatePropertyAll(
        Size(expanded ? double.infinity : 0, size.height),
      ),
      padding: WidgetStatePropertyAll(
        EdgeInsets.symmetric(
          horizontal: size.horizontalPadding,
          vertical: 0,
        ),
      ),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          side: border,
        ),
      ),
    );

    final button = ElevatedButton(
      onPressed: effectiveOnPressed,
      style: buttonStyle,
      child: child,
    );

    if (expanded) {
      return SizedBox(width: double.infinity, child: button);
    }
    return button;
  }
}
