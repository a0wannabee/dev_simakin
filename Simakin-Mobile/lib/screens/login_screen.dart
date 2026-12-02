import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';

/// LoginScreen — sesuai Figma "00 - Login" (MOBILE — SISWA).
///
/// - Login siswa memakai NIS + kata sandi (dikirim ke API sebagai `username`).
/// - Shake animation saat login gagal, pesan error dari [AuthProvider].
/// - GoRouter redirect ke /home otomatis setelah login sukses.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  late final AnimationController _entryController;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  late final AnimationController _shakeController;
  late final Animation<double> _shakeAnim;

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnim = CurvedAnimation(parent: _entryController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.04),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _entryController, curve: Curves.easeOut));

    _shakeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 480));
    _shakeAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -10.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -10.0, end: 10.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 10.0, end: -7.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -7.0, end: 7.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 7.0, end: 0.0), weight: 1),
    ]).animate(CurvedAnimation(parent: _shakeController, curve: Curves.linear));

    _entryController.forward();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _entryController.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    context.read<AuthProvider>().clearError();
    if (!_formKey.currentState!.validate()) return;

    final success = await context.read<AuthProvider>().login(
      _usernameController.text.trim(),
      _passwordController.text,
    );

    if (!success && mounted) {
      _shakeController.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isLoading = auth.isLoading;
    final errorMessage = auth.errorMessage;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: FadeTransition(
        opacity: _fadeAnim,
        child: SlideTransition(
          position: _slideAnim,
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 390 + AppSpace.s32),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        // Brand band biru 288px + dekorasi lingkaran (Figma 1480:35995).
                        const Positioned(top: 0, left: 0, right: 0, child: _BrandBand()),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(AppSpace.s16, 240, AppSpace.s16, 0),
                          child: Column(
                            children: [
                              AnimatedBuilder(
                                animation: _shakeAnim,
                                builder: (context, child) =>
                                    Transform.translate(offset: Offset(_shakeAnim.value, 0), child: child),
                                child: _buildFormCard(isLoading, errorMessage),
                              ),
                              const SizedBox(height: AppSpace.s16),
                              _buildHelpNotice(),
                              const SizedBox(height: AppSpace.s24),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // Footer menempel di bawah layar (atau setelah konten bila konten lebih tinggi).
              SliverFillRemaining(
                hasScrollBody: false,
                child: Align(alignment: Alignment.bottomCenter, child: _buildFooter()),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Kartu form ─────────────────────────────────────────────────────────
  Widget _buildFormCard(bool isLoading, String? errorMessage) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpace.s24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.xxl),
        border: Border.all(color: AppColors.borderSubtle.withValues(alpha: 0.8)),
        boxShadow: const [
          BoxShadow(color: Color(0x0D000000), offset: Offset(0, 10), blurRadius: 35, spreadRadius: -4),
          BoxShadow(color: Color(0x08000000), offset: Offset(0, 2), blurRadius: 10, spreadRadius: -2),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Masuk Akun Siswa', style: AppText.headingSmBold),
            const SizedBox(height: AppSpace.s6),
            Text(
              'Pakai NIS dan kata sandi dari sekolah.',
              style: AppText.bodyMd.copyWith(color: AppColors.textStrong),
            ),
            const SizedBox(height: AppSpace.s20),
            if (errorMessage != null) ...[
              _buildErrorBanner(errorMessage),
              const SizedBox(height: AppSpace.s16),
            ],
            _buildLabel('NIS (Nomor Induk Siswa)'),
            const SizedBox(height: AppSpace.s6),
            TextFormField(
              key: const Key('login_username_field'),
              controller: _usernameController,
              keyboardType: TextInputType.text,
              textInputAction: TextInputAction.next,
              enabled: !isLoading,
              style: AppText.bodyMd,
              onChanged: (_) => context.read<AuthProvider>().clearError(),
              decoration: _inputDecoration(
                hint: 'Contoh: 21.8492',
                icon: LucideIcons.userRoundCheck,
                iconSize: 16,
              ),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'NIS tidak boleh kosong' : null,
            ),
            const SizedBox(height: AppSpace.s16),
            _buildLabel('Password'),
            const SizedBox(height: AppSpace.s6),
            TextFormField(
              key: const Key('login_password_field'),
              controller: _passwordController,
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.done,
              enabled: !isLoading,
              style: AppText.bodyMd,
              onFieldSubmitted: (_) => isLoading ? null : _handleLogin(),
              onChanged: (_) => context.read<AuthProvider>().clearError(),
              decoration: _inputDecoration(hint: '••••••••', icon: LucideIcons.keyRound, iconSize: 20)
                  .copyWith(
                    suffixIcon: IconButton(
                      tooltip: _obscurePassword ? 'Tampilkan kata sandi' : 'Sembunyikan kata sandi',
                      icon: Icon(
                        _obscurePassword ? LucideIcons.eyeOff : LucideIcons.eye,
                        size: 20,
                        color: AppColors.textTertiary,
                      ),
                      onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Password tidak boleh kosong';
                if (v.length < 6) return 'Password minimal 6 karakter';
                return null;
              },
            ),
            const SizedBox(height: AppSpace.s16),
            _buildLoginButton(isLoading),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) => Text(text, style: AppText.labelMdSemibold);

  InputDecoration _inputDecoration({required String hint, required IconData icon, required double iconSize}) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      borderSide: const BorderSide(color: AppColors.borderStrong),
    );
    return InputDecoration(
      hintText: hint,
      hintStyle: AppText.bodyMd.copyWith(color: AppColors.textPlaceholder),
      prefixIcon: Padding(
        padding: const EdgeInsets.only(left: 15, right: AppSpace.s12),
        child: Icon(icon, size: iconSize, color: AppColors.iconDefault),
      ),
      prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
      filled: true,
      fillColor: AppColors.surface,
      isDense: true,
      // Figma: tinggi field 48px.
      constraints: const BoxConstraints(minHeight: 48),
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
      border: border,
      enabledBorder: border,
      disabledBorder: border,
      focusedBorder: border.copyWith(borderSide: const BorderSide(color: AppColors.brand, width: 1.5)),
      errorBorder: border.copyWith(borderSide: const BorderSide(color: AppColors.error)),
      focusedErrorBorder: border.copyWith(borderSide: const BorderSide(color: AppColors.error, width: 1.5)),
      errorStyle: AppText.caption.copyWith(color: AppColors.error),
    );
  }

  Widget _buildLoginButton(bool isLoading) {
    return Padding(
      padding: EdgeInsets.zero,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          boxShadow: const [BoxShadow(color: Color(0x592563EB), offset: Offset(0, 4), blurRadius: 7)],
        ),
        child: SizedBox(
          height: 52,
          child: ElevatedButton(
            key: const Key('login_button'),
            onPressed: isLoading ? null : _handleLogin,
            style: ElevatedButton.styleFrom(
              disabledBackgroundColor: AppColors.brand.withValues(alpha: 0.6),
              disabledForegroundColor: AppColors.textOnBrand,
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: isLoading
                  ? const SizedBox(
                      key: ValueKey('loading'),
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.textOnBrand),
                    )
                  : Row(
                      key: const ValueKey('label'),
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Masuk ke Aplikasi',
                          style: AppText.bodyMdSemibold.copyWith(color: AppColors.textOnBrand),
                        ),
                        const SizedBox(width: AppSpace.s8),
                        const Icon(LucideIcons.arrowRight, size: 19.2, color: AppColors.textOnBrand),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorBanner(String message) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: AppColors.errorLight,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.errorBorder),
      ),
      child: Row(
        children: [
          const Icon(LucideIcons.circleAlert, color: AppColors.error, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(message, style: AppText.bodySm.copyWith(color: AppColors.error)),
          ),
        ],
      ),
    );
  }

  // ─── Kotak info kendala akses ───────────────────────────────────────────
  Widget _buildHelpNotice() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.brandSubtle.withValues(alpha: 0.7),
        border: Border.all(color: AppColors.brandBorder.withValues(alpha: 0.7)),
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: AppColors.brandMuted,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: const Icon(LucideIcons.shieldCheck, size: 16, color: AppColors.brandHover),
          ),
          const SizedBox(width: AppSpace.s12),
          Expanded(
            child: Text(
              'Tidak bisa masuk? Hubungi Guru Pembimbing atau Admin Hubin.',
              style: AppText.caption.copyWith(color: AppColors.brandHover),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Padding(
      padding: EdgeInsets.fromLTRB(AppSpace.s16, 0, AppSpace.s16, 28 + MediaQuery.paddingOf(context).bottom),
      child: Text(
        'Sistem Informasi Manajemen\nAktivitas & Kegiatan Industri',
        textAlign: TextAlign.center,
        style: AppText.labelMdMedium.copyWith(color: AppColors.textTertiary, height: 1.5),
      ),
    );
  }
}

/// Brand band login: biru, sudut bawah 32, dua lingkaran dekorasi, logo, nama app & sekolah.
class _BrandBand extends StatelessWidget {
  const _BrandBand();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
      child: Container(
        height: 288,
        color: AppColors.brand,
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned(
              right: -90,
              top: -110,
              child: SvgPicture.asset('assets/figma/login_deco_kanan.svg', width: 246, height: 246),
            ),
            Positioned(
              left: -90,
              top: 150,
              child: SvgPicture.asset('assets/figma/login_deco_kiri.svg', width: 200, height: 200),
            ),
            Positioned(
              top: 56,
              left: 0,
              right: 0,
              child: Center(child: SvgPicture.asset('assets/figma/logo_mark_80.svg', width: 80, height: 80)),
            ),
            Positioned(
              top: 142,
              left: 0,
              right: 0,
              child: Text(
                'SimakIn',
                textAlign: TextAlign.center,
                style: AppText.headingLgBold.copyWith(
                  color: AppColors.textOnBrand,
                  letterSpacing: 0,
                  height: 1.5,
                ),
              ),
            ),
            Positioned(
              top: 184,
              left: 0,
              right: 0,
              child: Text(
                'SMK Negeri 1 Magelang',
                textAlign: TextAlign.center,
                style: AppText.bodyCompactMedium.copyWith(color: AppColors.textOnBrand, height: 1.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
