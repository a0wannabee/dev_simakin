import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

/// AppModal — Widget modal/dialog reusable untuk konfirmasi, form, atau info.
///
/// Gunakan [AppModal.show] sebagai static helper:
/// ```dart
/// AppModal.show(
///   context: context,
///   title: 'Konfirmasi',
///   body: Text('Apakah kamu yakin?'),
///   confirmLabel: 'Ya, Hapus',
///   confirmColor: AppColors.error,
///   onConfirm: () { /* aksi */ },
/// );
/// ```
class AppModal extends StatelessWidget {
  final String title;
  final Widget body;
  final String? confirmLabel;
  final String cancelLabel;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;
  final Color? confirmColor;
  final bool isDestructive;
  final bool showCancel;
  final Widget? icon;
  final bool barrierDismissible;

  const AppModal({
    super.key,
    required this.title,
    required this.body,
    this.confirmLabel,
    this.cancelLabel = 'Batal',
    this.onConfirm,
    this.onCancel,
    this.confirmColor,
    this.isDestructive = false,
    this.showCancel = true,
    this.icon,
    this.barrierDismissible = true,
  });

  /// Static helper untuk menampilkan modal dengan mudah.
  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    required Widget body,
    String? confirmLabel,
    String cancelLabel = 'Batal',
    VoidCallback? onConfirm,
    VoidCallback? onCancel,
    Color? confirmColor,
    bool isDestructive = false,
    bool showCancel = true,
    Widget? icon,
    bool barrierDismissible = true,
  }) {
    return showDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      barrierColor: Colors.black.withOpacity(0.5),
      builder: (_) => AppModal(
        title: title,
        body: body,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        onConfirm: onConfirm,
        onCancel: onCancel,
        confirmColor: confirmColor,
        isDestructive: isDestructive,
        showCancel: showCancel,
        icon: icon,
        barrierDismissible: barrierDismissible,
      ),
    );
  }

  /// Menampilkan modal konfirmasi hapus siap pakai.
  static Future<bool> confirm({
    required BuildContext context,
    String title = 'Konfirmasi Hapus',
    String message = 'Data yang dihapus tidak dapat dikembalikan.',
    String confirmLabel = 'Ya, Hapus',
  }) async {
    final result = await show<bool>(
      context: context,
      title: title,
      isDestructive: true,
      confirmLabel: confirmLabel,
      icon: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.errorLight,
          shape: BoxShape.circle,
        ),
        child: const Icon(LucideIcons.trash2, color: AppColors.error, size: 28),
      ),
      body: Text(
        message,
        style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary),
        textAlign: TextAlign.center,
      ),
      onConfirm: () => Navigator.of(context).pop(true),
      onCancel: () => Navigator.of(context).pop(false),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final effectiveConfirmColor = isDestructive
        ? AppColors.error
        : (confirmColor ?? AppColors.primary);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: AppColors.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Icon (opsional)
            if (icon != null) ...[
              Center(child: icon!),
              const SizedBox(height: 16),
            ],
            // Title
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
              textAlign: icon != null ? TextAlign.center : TextAlign.left,
            ),
            const SizedBox(height: 12),
            // Body
            body,
            const SizedBox(height: 24),
            // Actions
            Row(
              children: [
                if (showCancel)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onCancel ?? () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: AppColors.border),
                        foregroundColor: AppColors.textSecondary,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                        textStyle: GoogleFonts.poppins(
                            fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                      child: Text(cancelLabel),
                    ),
                  ),
                if (showCancel && confirmLabel != null) const SizedBox(width: 12),
                if (confirmLabel != null)
                  Expanded(
                    child: ElevatedButton(
                      onPressed: onConfirm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: effectiveConfirmColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                        textStyle: GoogleFonts.poppins(
                            fontSize: 14, fontWeight: FontWeight.w600),
                        elevation: 0,
                      ),
                      child: Text(confirmLabel!),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// AppBottomSheet — Reusable bottom sheet modal.
class AppBottomSheet extends StatelessWidget {
  final String? title;
  final Widget child;
  final bool showHandle;
  final double? height;
  final EdgeInsetsGeometry? padding;

  const AppBottomSheet({
    super.key,
    this.title,
    required this.child,
    this.showHandle = true,
    this.height,
    this.padding,
  });

  static Future<T?> show<T>({
    required BuildContext context,
    required Widget child,
    String? title,
    bool showHandle = true,
    double? height,
    bool isDismissible = true,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isDismissible: isDismissible,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.5),
      builder: (_) => AppBottomSheet(
        title: title,
        showHandle: showHandle,
        height: height,
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showHandle)
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          if (title != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
              child: Text(
                title!,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          Flexible(
            child: SingleChildScrollView(
              padding: padding ?? const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}
