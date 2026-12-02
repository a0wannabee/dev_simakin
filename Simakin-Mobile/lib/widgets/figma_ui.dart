import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_theme.dart';

/// Komponen UI bersama, diterjemahkan dari Figma "MOBILE — SISWA".
/// Ikon pakai Lucide (sesuai komponen Icon di Figma, node 306:14560).

/// App Bar utama (Home): logo SimakIn + nama sekolah + bel notifikasi.
class SimakinHeaderBar extends StatelessWidget implements PreferredSizeWidget {
  final bool hasUnread;
  final VoidCallback? onBellTap;

  /// Ganti tombol bel dengan widget lain (mis. di onboarding). Null = bel.
  final Widget? trailing;
  final bool showBell;
  const SimakinHeaderBar({
    super.key,
    this.hasUnread = true,
    this.onBellTap,
    this.trailing,
    this.showBell = true,
  });

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64 + MediaQuery.paddingOf(context).top,
      padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top, left: 16, right: 16),
      decoration: const BoxDecoration(
        color: Color(0xD9F8FAFC), // bg/canvas 85%
        boxShadow: [BoxShadow(color: Color(0x0A000000), blurRadius: 8, offset: Offset(0, 1))],
      ),
      child: Row(
        children: [
          SvgPicture.asset('assets/figma/logo_mark.svg', width: 32, height: 32),
          const SizedBox(width: 8),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('SimakIn', style: AppText.titleMdBold.copyWith(letterSpacing: -0.32)),
              Text(
                'SMK NEGERI 1 MAGELANG',
                style: AppText.captionMedium.copyWith(color: AppColors.textTertiary),
              ),
            ],
          ),
          const Spacer(),
          ?trailing,
          if (trailing == null && showBell)
            GestureDetector(
              onTap: onBellTap,
              child: SizedBox(
                width: 40,
                height: 40,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.brandSubtle,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                      ),
                      child: const Icon(LucideIcons.bell, size: 20, color: AppColors.brand),
                    ),
                    if (hasUnread)
                      Positioned(
                        left: 29,
                        top: 1,
                        child: Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: AppColors.error,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.surface, width: 2),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// App Bar halaman detail: tombol back 44px + judul (Title/LG/Semibold).
class PageAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final VoidCallback? onBack;
  final bool showBack;
  const PageAppBar({super.key, required this.title, this.actions, this.onBack, this.showBack = true});

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    // Figma App Bar: bg/canvas 90% + bayangan halus 0 1 8 rgba(0,0,0,.04), tanpa garis.
    return AppBar(
      backgroundColor: AppColors.canvas.withValues(alpha: 0.9),
      shadowColor: const Color(0x0A000000),
      elevation: 0,
      flexibleSpace: const DecoratedBox(
        decoration: BoxDecoration(
          boxShadow: [BoxShadow(color: Color(0x0A000000), offset: Offset(0, 1), blurRadius: 8)],
        ),
      ),
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      titleSpacing: showBack ? 0 : 16,
      leadingWidth: showBack ? 52 : 0,
      leading: showBack
          ? Padding(
              padding: const EdgeInsets.only(left: 8),
              child: IconButton(
                constraints: const BoxConstraints.tightFor(width: 44, height: 44),
                icon: const Icon(LucideIcons.chevronLeft, size: 24, color: AppColors.textPrimary),
                onPressed: onBack ?? () => Navigator.of(context).maybePop(),
              ),
            )
          : null,
      title: Text(title, style: AppText.titleLg),
      actions: actions,
    );
  }
}

/// Kotak ikon (Icon Bubble) 40x40 radius 12.
class IconBubble extends StatelessWidget {
  final IconData icon;
  final Color background;
  final Color color;
  final double size;
  final double iconSize;
  final double radius;
  const IconBubble({
    super.key,
    required this.icon,
    this.background = AppColors.brandSubtle,
    this.color = AppColors.brand,
    this.size = 40,
    this.iconSize = 20,
    this.radius = AppRadius.lg,
  });

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(radius)),
    child: Icon(icon, size: iconSize, color: color),
  );
}

enum ChipTone { neutral, success, warning, danger, brand }

/// Chip status (pill) dengan titik / ikon kecil.
class StatusChip extends StatelessWidget {
  final String label;
  final ChipTone tone;
  final IconData? icon;
  final bool dot;
  const StatusChip({
    super.key,
    required this.label,
    this.tone = ChipTone.neutral,
    this.icon,
    this.dot = false,
  });

  (Color, Color, Color) get _c => switch (tone) {
    ChipTone.success => (AppColors.successLight, AppColors.successBorder, AppColors.success),
    ChipTone.warning => (AppColors.warningLight, AppColors.warningBorder, AppColors.warning),
    ChipTone.danger => (AppColors.errorLight, AppColors.errorBorder, AppColors.error),
    ChipTone.brand => (AppColors.brandSubtle, AppColors.brandBorder, AppColors.brand),
    ChipTone.neutral => (AppColors.neutralBg, AppColors.border, AppColors.neutralFg),
  };

  @override
  Widget build(BuildContext context) {
    final (bg, bd, fg) = _c;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: bd),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
          ] else if (icon != null) ...[
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 4),
          ],
          Text(label, style: AppText.captionSemibold.copyWith(color: fg)),
        ],
      ),
    );
  }
}

/// Kartu permukaan putih: radius 16, border/subtle, Shadow/XS.
class SurfaceCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  const SurfaceCard({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.onTap});

  @override
  Widget build(BuildContext context) {
    final card = Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.borderSubtle),
        boxShadow: AppShadow.xs,
      ),
      child: child,
    );
    if (onTap == null) return card;
    return GestureDetector(onTap: onTap, behavior: HitTestBehavior.opaque, child: card);
  }
}

/// Bottom Nav siswa (Figma: Siswa/Bottom Nav 458:45876):
/// Home, Aktivitas, Chat (FAB tengah), Riwayat, Profile.
class SiswaBottomNav extends StatelessWidget {
  final int currentIndex; // 0 home, 1 aktivitas, 2 chat, 3 riwayat, 4 profil
  final ValueChanged<int> onTap;
  const SiswaBottomNav({super.key, required this.currentIndex, required this.onTap});

  // Label & ikon sesuai Figma: Home, Aktivitas, Chat (FAB slot), Riwayat, Profile
  static const _items = [
    (LucideIcons.house, 'Home'),
    (LucideIcons.clipboardCheck, 'Aktivitas'),
    (LucideIcons.messageCircle, 'Chat'), // slot kosong, FAB di atasnya
    (LucideIcons.history, 'Riwayat'),
    (LucideIcons.userRound, 'Profile'),
  ];

  /// Figma: Home/Aktivitas/Chat slate/600, Riwayat/Profile neutral/600.
  static Color _inactiveColor(int i) => i >= 3 ? AppColors.neutral600 : AppColors.textSecondary;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    // Tinggi total: 64px nav + safe area bawah, plus ruang FAB (-18px dari top)
    return SizedBox(
      height: 82 + bottom,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // ── Dock shape SVG (putih, tonjolan tengah untuk FAB) ──────────────
          Positioned.fill(
            bottom: bottom,
            child: SvgPicture.asset('assets/figma/nav_dock.svg', fit: BoxFit.fill),
          ),
          // Tutup safe area bawah dengan warna surface agar tidak transparan
          if (bottom > 0)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: bottom,
              child: const ColoredBox(color: AppColors.surface),
            ),

          // ── Row item navigasi ───────────────────────────────────────────────
          Positioned(
            left: 12,
            right: 12,
            bottom: bottom,
            height: 64,
            child: Row(
              children: List.generate(_items.length, (i) {
                final (icon, label) = _items[i];
                final isActive = currentIndex == i;
                final isChatSlot = i == 2;

                return Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onTap(i),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (isChatSlot)
                          // Spacer kosong setinggi icon — FAB menggantikan slot ini
                          const SizedBox(height: 25)
                        else
                          // Pill aktif: 39×25, radius full, brandMuted (#DBEAFE)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: 39,
                            height: 25,
                            decoration: BoxDecoration(
                              color: isActive ? AppColors.brandMuted : Colors.transparent,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Icon(
                              icon,
                              size: 20,
                              // Aktif: brand; tidak aktif: warna per item sesuai Figma.
                              color: isActive ? AppColors.brand : _inactiveColor(i),
                            ),
                          ),
                        const SizedBox(height: 2),
                        Text(
                          label,
                          // Figma: Label/MD/Medium; aktif slate/900, tidak aktif per item.
                          style: AppText.labelMdMedium.copyWith(
                            color: isActive && !isChatSlot ? AppColors.textPrimary : _inactiveColor(i),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),

          // ── Chat FAB (Ring + Icon, posisi top: -15px dari bottom nav) ──────
          // Figma: FAB Ring (50×40) di left:170, top:-15; FAB Icon (20×20) di left:185, top:-5
          Positioned(
            top: 3, // Figma: -15px dari baris item (baris item mulai 18px di bawah atas dock)
            left: 0,
            right: 0,
            child: Center(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onTap(2),
                child: SizedBox(
                  width: 50,
                  height: 40,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // Ring background (dari Figma: nav_fab_ring.svg, atau fallback container)
                      Positioned.fill(
                        child: SvgPicture.asset(
                          'assets/figma/nav_fab_ring.svg',
                          fit: BoxFit.fill,
                          // Fallback jika SVG ring tidak ada
                          placeholderBuilder: (_) => Container(
                            decoration: BoxDecoration(
                              color: AppColors.brand,
                              borderRadius: BorderRadius.circular(19),
                              boxShadow: const [
                                BoxShadow(color: Color(0x402563EB), blurRadius: 12, offset: Offset(0, 4)),
                              ],
                            ),
                          ),
                        ),
                      ),
                      // Icon di tengah FAB
                      Center(child: SvgPicture.asset('assets/figma/nav_fab_icon.svg', width: 20, height: 20)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
