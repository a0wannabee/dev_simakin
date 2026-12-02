import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

/// AppMap — Komponen peta reusable.
///
/// Widget ini menampilkan area peta interaktif (menggunakan WebView/flutter_map).
/// Saat ini menggunakan placeholder UI; integrasikan dengan paket peta
/// pilihan (flutter_map + OSM, google_maps_flutter, dll) di [_MapPlaceholder].
///
/// Contoh penggunaan:
/// ```dart
/// AppMap(
///   latitude: -7.4778,
///   longitude: 110.2177,
///   zoom: 15.0,
///   markerLabel: 'SMKN 1 Magelang',
///   height: 280,
///   showControls: true,
///   onLocationPicked: (lat, lng) { ... },
/// )
/// ```
class AppMapMarker {
  final double latitude;
  final double longitude;
  final String? label;
  final Color? color;

  const AppMapMarker({
    required this.latitude,
    required this.longitude,
    this.label,
    this.color,
  });
}

class AppMap extends StatefulWidget {
  final double latitude;
  final double longitude;
  final double zoom;
  final String? markerLabel;
  final double height;
  final bool showControls;
  final bool interactive;
  final List<AppMapMarker> extraMarkers;
  final Function(double lat, double lng)? onLocationPicked;
  final VoidCallback? onOpenMaps;
  final BorderRadius? borderRadius;

  const AppMap({
    super.key,
    required this.latitude,
    required this.longitude,
    this.zoom = 15.0,
    this.markerLabel,
    this.height = 200,
    this.showControls = true,
    this.interactive = false,
    this.extraMarkers = const [],
    this.onLocationPicked,
    this.onOpenMaps,
    this.borderRadius,
  });

  @override
  State<AppMap> createState() => _AppMapState();
}

class _AppMapState extends State<AppMap> {
  double _currentZoom = 15.0;

  @override
  void initState() {
    super.initState();
    _currentZoom = widget.zoom;
  }

  String get _coordLabel =>
      '${widget.latitude.toStringAsFixed(6)}, ${widget.longitude.toStringAsFixed(6)}';

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Map Container
        ClipRRect(
          borderRadius: widget.borderRadius ?? BorderRadius.circular(14),
          child: SizedBox(
            width: double.infinity,
            height: widget.height,
            child: Stack(
              children: [
                // ── Ganti bagian ini dengan flutter_map atau google_maps ──────
                _MapPlaceholder(
                  latitude: widget.latitude,
                  longitude: widget.longitude,
                  markerLabel: widget.markerLabel,
                  zoom: _currentZoom,
                ),

                // Overlay gradient bawah
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 60,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          Colors.black.withOpacity(0.35),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),

                // Koordinat label
                Positioned(
                  bottom: 10,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      _coordLabel,
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),

                // Controls
                if (widget.showControls)
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Column(
                      children: [
                        _MapControlBtn(
                          icon: LucideIcons.plus,
                          onTap: () => setState(() => _currentZoom += 1),
                        ),
                        const SizedBox(height: 4),
                        _MapControlBtn(
                          icon: LucideIcons.minus,
                          onTap: () => setState(
                              () => _currentZoom = (_currentZoom - 1).clamp(1, 20)),
                        ),
                        if (widget.onOpenMaps != null) ...[
                          const SizedBox(height: 8),
                          _MapControlBtn(
                            icon: LucideIcons.externalLink,
                            onTap: widget.onOpenMaps!,
                          ),
                        ],
                      ],
                    ),
                  ),

                // Tap to pick location
                if (widget.onLocationPicked != null && widget.interactive)
                  Positioned.fill(
                    child: GestureDetector(
                      onTapUp: (details) {
                        widget.onLocationPicked!(widget.latitude, widget.longitude);
                      },
                      child: Container(color: Colors.transparent),
                    ),
                  ),
              ],
            ),
          ),
        ),

        // Location Info Bar
        if (widget.markerLabel != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    LucideIcons.mapPin,
                    size: 16,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.markerLabel!,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        _coordLabel,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (widget.onOpenMaps != null)
                  TextButton.icon(
                    onPressed: widget.onOpenMaps,
                    icon: const Icon(LucideIcons.navigation, size: 16),
                    label: Text(
                      'Buka',
                      style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      minimumSize: Size.zero,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

// ─── Map Placeholder ─────────────────────────────────────────────────────────
/// Placeholder UI peta. Ganti widget ini dengan flutter_map / google_maps.
class _MapPlaceholder extends StatelessWidget {
  final double latitude;
  final double longitude;
  final String? markerLabel;
  final double zoom;

  const _MapPlaceholder({
    required this.latitude,
    required this.longitude,
    required this.zoom,
    this.markerLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFECFDF5),
      child: Stack(
        children: [
          // Grid simulasi peta
          CustomPaint(
            size: Size.infinite,
            painter: _MapGridPainter(),
          ),
          // Marker tengah
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    markerLabel ?? 'Lokasi',
                    style: GoogleFonts.poppins(
                        fontSize: 11, color: Colors.white, fontWeight: FontWeight.w600),
                  ),
                ),
                Container(
                  width: 2,
                  height: 10,
                  color: AppColors.primary,
                ),
                const Icon(
                  LucideIcons.mapPin,
                  color: AppColors.primary,
                  size: 40,
                ),
              ],
            ),
          ),
          // Watermark
          Positioned(
            bottom: 6,
            right: 8,
            child: Text(
              'Zoom: ${zoom.toStringAsFixed(0)}x',
              style: GoogleFonts.poppins(
                fontSize: 10,
                color: Colors.black.withOpacity(0.4),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.green.withOpacity(0.08)
      ..strokeWidth = 1;

    const spacing = 30.0;
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    // Draw roads (simulasi)
    final roadPaint = Paint()
      ..color = Colors.white.withOpacity(0.7)
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
        Offset(0, size.height * 0.5), Offset(size.width, size.height * 0.5), roadPaint);
    canvas.drawLine(
        Offset(size.width * 0.4, 0), Offset(size.width * 0.4, size.height), roadPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─── Map Control Button ───────────────────────────────────────────────────────
class _MapControlBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _MapControlBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, size: 18, color: AppColors.textPrimary),
      ),
    );
  }
}
