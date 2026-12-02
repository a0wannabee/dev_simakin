import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

/// AppUploadFile — Widget upload file reusable.
///
/// Mendukung:
/// - Tampilan area drag/tap untuk upload
/// - Daftar file yang sudah diupload
/// - Validasi tipe dan ukuran file
/// - State: idle, loading, error, success
///
/// Contoh penggunaan:
/// ```dart
/// AppUploadFile(
///   label: 'Surat Izin',
///   allowedExtensions: ['pdf', 'jpg', 'png'],
///   maxSizeMb: 5,
///   onFilePicked: (fileName, bytes) { ... },
/// )
/// ```
enum UploadFileState { idle, loading, success, error }

class UploadedFileItem {
  final String name;
  final int sizeBytes;
  final String? url;
  final String? errorMessage;

  const UploadedFileItem({
    required this.name,
    required this.sizeBytes,
    this.url,
    this.errorMessage,
  });

  String get sizeLabel {
    if (sizeBytes < 1024) return '$sizeBytes B';
    if (sizeBytes < 1024 * 1024) return '${(sizeBytes / 1024).toStringAsFixed(1)} KB';
    return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

class AppUploadFile extends StatefulWidget {
  final String label;
  final List<String> allowedExtensions;
  final double maxSizeMb;
  final bool multiple;
  final bool required;
  final String? helperText;
  final List<UploadedFileItem> uploadedFiles;
  final Future<void> Function(String fileName, int sizeBytes)? onFilePicked;
  final VoidCallback? onPickTap; // trigger file picker
  final Function(int index)? onRemove;
  final UploadFileState state;
  final String? errorMessage;

  const AppUploadFile({
    super.key,
    required this.label,
    this.allowedExtensions = const ['pdf', 'jpg', 'jpeg', 'png'],
    this.maxSizeMb = 10,
    this.multiple = false,
    this.required = false,
    this.helperText,
    this.uploadedFiles = const [],
    this.onFilePicked,
    this.onPickTap,
    this.onRemove,
    this.state = UploadFileState.idle,
    this.errorMessage,
  });

  @override
  State<AppUploadFile> createState() => _AppUploadFileState();
}

class _AppUploadFileState extends State<AppUploadFile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnim;
  bool _isDragOver = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Color get _borderColor {
    if (widget.state == UploadFileState.error) return AppColors.error;
    if (widget.state == UploadFileState.success) return AppColors.success;
    if (_isDragOver) return AppColors.primary;
    return AppColors.border;
  }

  Color get _bgColor {
    if (widget.state == UploadFileState.error) return AppColors.errorLight;
    if (widget.state == UploadFileState.success) return AppColors.successLight;
    if (_isDragOver) return AppColors.primaryLight;
    return AppColors.surfaceVariant;
  }

  IconData _iconForExtension(String ext) {
    switch (ext.toLowerCase()) {
      case 'pdf': return LucideIcons.fileText;
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'gif':
        return LucideIcons.image;
      case 'doc':
      case 'docx': return LucideIcons.fileText;
      case 'xls':
      case 'xlsx': return LucideIcons.sheet;
      default: return LucideIcons.file;
    }
  }

  Color _colorForExtension(String ext) {
    switch (ext.toLowerCase()) {
      case 'pdf': return AppColors.error;
      case 'jpg':
      case 'jpeg':
      case 'png': return AppColors.info;
      case 'doc':
      case 'docx': return const Color(0xFF2563EB);
      case 'xls':
      case 'xlsx': return AppColors.success;
      default: return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label
        Row(
          children: [
            Text(
              widget.label,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
            if (widget.required) ...[
              const SizedBox(width: 4),
              const Text('*', style: TextStyle(color: AppColors.error, fontSize: 14)),
            ],
          ],
        ),
        const SizedBox(height: 8),

        // Drop Zone
        GestureDetector(
          onTap: widget.onPickTap,
          child: MouseRegion(
            onEnter: (_) => setState(() => _isDragOver = true),
            onExit: (_) => setState(() => _isDragOver = false),
            cursor: SystemMouseCursors.click,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
              decoration: BoxDecoration(
                color: _bgColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _borderColor,
                  width: _isDragOver ? 2 : 1.5,
                  style: BorderStyle.solid,
                ),
              ),
              child: widget.state == UploadFileState.loading
                  ? _buildLoadingState()
                  : _buildIdleState(),
            ),
          ),
        ),

        // File List
        if (widget.uploadedFiles.isNotEmpty) ...[
          const SizedBox(height: 10),
          ...widget.uploadedFiles.asMap().entries.map(
            (entry) => _FileItemTile(
              file: entry.value,
              index: entry.key,
              onRemove: widget.onRemove,
              iconData: _iconForExtension(
                  entry.value.name.split('.').last),
              iconColor: _colorForExtension(
                  entry.value.name.split('.').last),
            ),
          ),
        ],

        // Helper / Error
        if (widget.errorMessage != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              children: [
                const Icon(LucideIcons.circleAlert,
                    size: 12, color: AppColors.error),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    widget.errorMessage!,
                    style: GoogleFonts.poppins(
                        fontSize: 11, color: AppColors.error),
                  ),
                ),
              ],
            ),
          )
        else if (widget.helperText != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              widget.helperText!,
              style: GoogleFonts.poppins(
                  fontSize: 11, color: AppColors.textTertiary),
            ),
          ),
      ],
    );
  }

  Widget _buildLoadingState() {
    return Column(
      children: [
        ScaleTransition(
          scale: _pulseAnim,
          child: const SizedBox(
            width: 32,
            height: 32,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: AppColors.primary,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Mengunggah file...',
          style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildIdleState() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.08),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            LucideIcons.cloudUpload,
            size: 32,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 12),
        RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textSecondary),
            children: [
              const TextSpan(text: 'Ketuk untuk '),
              TextSpan(
                text: 'pilih file',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '${widget.allowedExtensions.map((e) => e.toUpperCase()).join(', ')} • Maks ${widget.maxSizeMb.toStringAsFixed(0)} MB',
          style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textTertiary),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _FileItemTile extends StatelessWidget {
  final UploadedFileItem file;
  final int index;
  final Function(int)? onRemove;
  final IconData iconData;
  final Color iconColor;

  const _FileItemTile({
    required this.file,
    required this.index,
    required this.iconData,
    required this.iconColor,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(iconData, size: 20, color: iconColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  file.name,
                  style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  file.errorMessage ?? file.sizeLabel,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: file.errorMessage != null
                        ? AppColors.error
                        : AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          if (file.errorMessage == null)
            const Icon(LucideIcons.circleCheck, size: 18, color: AppColors.success),
          if (onRemove != null) ...[
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () => onRemove!(index),
              child: const Icon(LucideIcons.x,
                  size: 18, color: AppColors.textTertiary),
            ),
          ],
        ],
      ),
    );
  }
}
