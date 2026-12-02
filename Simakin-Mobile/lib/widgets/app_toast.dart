import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

/// AppToast — Notifikasi toast reusable (snackbar bergaya).
///
/// Gunakan [AppToast.show] untuk menampilkan toast:
/// ```dart
/// AppToast.show(context, message: 'Data berhasil disimpan!');
/// AppToast.success(context, message: 'Presensi berhasil!');
/// AppToast.error(context, message: 'Gagal memuat data.');
/// AppToast.warning(context, message: 'Koneksi tidak stabil.');
/// AppToast.info(context, message: 'Data sedang dimuat...');
/// ```
enum ToastType { success, error, warning, info }

class AppToast {
  AppToast._();

  static void show(
    BuildContext context, {
    required String message,
    ToastType type = ToastType.info,
    Duration duration = const Duration(seconds: 3),
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: _ToastContent(message: message, type: type),
        backgroundColor: Colors.transparent,
        elevation: 0,
        padding: EdgeInsets.zero,
        margin: const EdgeInsets.only(bottom: 16, left: 16, right: 16),
        behavior: SnackBarBehavior.floating,
        duration: duration,
        action: actionLabel != null
            ? SnackBarAction(
                label: actionLabel,
                textColor: _toastData(type).color,
                onPressed: onAction ?? () {},
              )
            : null,
      ),
    );
  }

  static void success(BuildContext context, {required String message, Duration? duration}) {
    show(context, message: message, type: ToastType.success, duration: duration ?? const Duration(seconds: 3));
  }

  static void error(BuildContext context, {required String message, Duration? duration}) {
    show(context, message: message, type: ToastType.error, duration: duration ?? const Duration(seconds: 4));
  }

  static void warning(BuildContext context, {required String message, Duration? duration}) {
    show(context, message: message, type: ToastType.warning, duration: duration ?? const Duration(seconds: 3));
  }

  static void info(BuildContext context, {required String message, Duration? duration}) {
    show(context, message: message, type: ToastType.info, duration: duration ?? const Duration(seconds: 3));
  }
}

class _ToastData {
  final Color color;
  final Color bgColor;
  final IconData icon;

  const _ToastData({required this.color, required this.bgColor, required this.icon});
}

_ToastData _toastData(ToastType type) {
  switch (type) {
    case ToastType.success:
      return const _ToastData(
        color: AppColors.success,
        bgColor: AppColors.successLight,
        icon: LucideIcons.circleCheck,
      );
    case ToastType.error:
      return const _ToastData(
        color: AppColors.error,
        bgColor: AppColors.errorLight,
        icon: LucideIcons.circleAlert,
      );
    case ToastType.warning:
      return const _ToastData(
        color: AppColors.warning,
        bgColor: AppColors.warningLight,
        icon: LucideIcons.triangleAlert,
      );
    case ToastType.info:
      return const _ToastData(
        color: AppColors.info,
        bgColor: AppColors.infoLight,
        icon: LucideIcons.info,
      );
  }
}

class _ToastContent extends StatelessWidget {
  final String message;
  final ToastType type;

  const _ToastContent({required this.message, required this.type});

  @override
  Widget build(BuildContext context) {
    final data = _toastData(type);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: data.bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: data.color.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: data.color.withOpacity(0.15),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: data.color.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(data.icon, color: data.color, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          GestureDetector(
            onTap: () => ScaffoldMessenger.of(context).hideCurrentSnackBar(),
            child: Icon(LucideIcons.x, size: 16, color: data.color.withOpacity(0.6)),
          ),
        ],
      ),
    );
  }
}
