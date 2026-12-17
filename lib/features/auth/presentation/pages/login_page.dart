import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/vistara_button.dart';
import '../providers/auth_provider.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({
    this.redirectTo,
    super.key,
  });

  final String? redirectTo;

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final success = await ref.read(authProvider.notifier).login(
      email: _emailController.text,
      password: _passwordController.text,
    );
    if (!mounted || !success) return;

    final target = widget.redirectTo;
    if (target != null && target.startsWith('/')) {
      context.go(target);
      return;
    }
    context.goNamed('destinations');
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final isDesktop = MediaQuery.sizeOf(context).width >= 860;
    final requiresLoginForReservation = widget.redirectTo != null;
    final textTheme = Theme.of(context).textTheme;

    final formContent = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 400),
      child: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Centered Vistara App Icon (klik untuk kembali ke Beranda)
              Center(
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: () => context.goNamed('landing'),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.24),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.asset(
                          'assets/branding/vistara_app_icon.png',
                          width: 72,
                          height: 72,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Masuk ke Vistara',
                style: textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.6,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                'Jelajah destinasi, atur kunjunganmu.',
                style: textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),

              if (requiresLoginForReservation) ...[
                const SizedBox(height: AppSpacing.lg),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.35),
                    ),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.lock_outline_rounded,
                        size: 18,
                        color: AppColors.primaryDark,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Silakan masuk terlebih dahulu untuk membuat atau melihat reservasi.',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              if (authState.errorMessage != null) ...[
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.errorSoft,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    border: Border.all(
                      color: AppColors.error.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        size: 18,
                        color: AppColors.errorText,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          authState.errorMessage!,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppColors.errorText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: AppSpacing.xxl),

              const _InputLabel(text: 'Email'),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Masukkan email akunmu terlebih dahulu.';
                  }
                  return null;
                },
                decoration: const InputDecoration(
                  hintText: 'user4@community.test',
                  prefixIcon: Icon(Icons.mail_outline_rounded, size: 20),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              const _InputLabel(text: 'Password'),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                onFieldSubmitted: (_) => _handleLogin(),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Masukkan password akunmu.';
                  }
                  return null;
                },
                decoration: InputDecoration(
                  hintText: 'Masukkan password',
                  prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
                  suffixIcon: IconButton(
                    tooltip: _obscurePassword
                        ? 'Tampilkan password'
                        : 'Sembunyikan password',
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 20,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: AppSpacing.xl),
              VistaraButton(
                label: 'Masuk',
                icon: Icons.arrow_forward_rounded,
                size: VistaraButtonSize.lg,
                expanded: true,
                loading: authState.isLoading,
                onPressed: _handleLogin,
              ),
            ],
          ),
        ),
      ),
    );

    // Desktop: Split-Screen (Kiri Ilustrasi Vektor Rute + Digital Pass | Kanan Form Putih)
    if (isDesktop) {
      return Scaffold(
        backgroundColor: AppColors.surface,
        body: Row(
          children: [
            Expanded(
              flex: 6,
              child: _DesktopRouteArtPanel(
                onBackHome: () => context.goNamed('landing'),
              ),
            ),
            Expanded(
              flex: 5,
              child: SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSpacing.xxxl),
                    child: formContent,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    // Mobile: Clean Borderless White Centered Layout
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xl,
              vertical: AppSpacing.xxl,
            ),
            child: formContent,
          ),
        ),
      ),
    );
  }
}

/// Panel kiri desktop tanpa foto: menggabungkan latar peta rute Nusantara vektor,
/// kartu Digital Vistara Pass bergaya glassmorphic, dan 3 poin nilai utama.
class _DesktopRouteArtPanel extends StatelessWidget {
  const _DesktopRouteArtPanel({required this.onBackHome});

  final VoidCallback onBackHome;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.primaryGradientEnd],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Custom Vector Nusantara Route Map & Dot Grid Background
          const Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: _TravelRouteMapPainter()),
            ),
          ),

          // 2. Foreground Composition
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xxxl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InkWell(
                    onTap: onBackHome,
                    child: Image.asset(
                      'assets/branding/vistara_logo_white.png',
                      height: 28,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxxl),

                  // Brand Statement + 3 Crisp Value Bullets (di atas)
                  const Text.rich(
                    TextSpan(
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1.1,
                        height: 1.12,
                        color: Colors.white,
                      ),
                      children: [
                        TextSpan(text: 'Jelajah '),
                        TextSpan(
                          text: 'Nusantara,\n',
                          style: TextStyle(color: AppColors.secondaryLight),
                        ),
                        TextSpan(text: 'atur kunjunganmu.'),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const Wrap(
                    spacing: 18,
                    runSpacing: 10,
                    children: [
                      _ValueTag(label: 'Harga tiket transparan'),
                      _ValueTag(label: 'Rombongan 1–100 orang'),
                      _ValueTag(label: 'Pantau status real-time'),
                    ],
                  ),

                  const Spacer(),

                  // Centerpiece: Tilted Tactile Digital Boarding Pass (di bawah)
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: Transform.rotate(
                        angle: -0.028,
                        child: const _VectorBoardingPassCard(),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VectorBoardingPassCard extends StatelessWidget {
  const _VectorBoardingPassCard();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.22),
                Colors.white.withValues(alpha: 0.10),
              ],
            ),
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.34),
              width: 1.2,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Pass Header
              Row(
                children: [
                  const Expanded(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.location_on_rounded,
                          size: 16,
                          color: AppColors.secondaryLight,
                        ),
                        SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'VISTARA DIGITAL PASS',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.4,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      border: Border.all(
                        color: const Color(0xFF6EE7B7).withValues(alpha: 0.55),
                      ),
                    ),
                    child: const Text(
                      'TERKONFIRMASI',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.0,
                        color: Color(0xFFD1FAE5),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),

              // Route Graphic (IDN ----✈---- NTT)
              Row(
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'IDN',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'Berangkat',
                        style: TextStyle(fontSize: 11.5, color: Colors.white70),
                      ),
                    ],
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Row(
                        children: [
                          Expanded(
                            child: CustomPaint(
                              painter: _PassDashPainter(
                                color: Colors.white.withValues(alpha: 0.45),
                              ),
                              size: const Size(double.infinity, 2),
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8),
                            child: Icon(
                              Icons.explore_rounded,
                              size: 20,
                              color: AppColors.secondaryLight,
                            ),
                          ),
                          Expanded(
                            child: CustomPaint(
                              painter: _PassDashPainter(
                                color: Colors.white.withValues(alpha: 0.45),
                              ),
                              size: const Size(double.infinity, 2),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'NTT',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                          color: AppColors.secondaryLight,
                        ),
                      ),
                      Text(
                        'Pulau Padar',
                        style: TextStyle(fontSize: 11.5, color: Colors.white70),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Perforated Divider
              CustomPaint(
                painter: _PassDashPainter(
                  color: Colors.white.withValues(alpha: 0.30),
                ),
                size: const Size(double.infinity, 1.5),
              ),
              const SizedBox(height: 16),

              // Ticket Metadata + Minimalist Vector Barcode
              Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'KODE RESERVASI',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                            color: Colors.white70,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'VST-2026-041',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 92,
                    height: 30,
                    child: CustomPaint(
                      painter: _VectorBarcodePainter(
                        color: Colors.white.withValues(alpha: 0.80),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ValueTag extends StatelessWidget {
  const _ValueTag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.check_circle_rounded,
          size: 16,
          color: AppColors.secondaryLight,
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: Colors.white.withValues(alpha: 0.90),
          ),
        ),
      ],
    );
  }
}

/// CustomPainter untuk latar peta rute abstrak + dot grid + pin tujuan emas.
class _TravelRouteMapPainter extends CustomPainter {
  const _TravelRouteMapPainter();

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Subtle architectural dot grid
    final dotPaint = Paint()..color = Colors.white.withValues(alpha: 0.12);
    const step = 36.0;
    for (double x = 24; x < size.width; x += step) {
      for (double y = 24; y < size.height; y += step) {
        canvas.drawCircle(Offset(x, y), 1.3, dotPaint);
      }
    }

    // 2. Flowing curved travel route arc across the canvas
    final arcPath = Path()
      ..moveTo(-40, size.height * 0.72)
      ..cubicTo(
        size.width * 0.25,
        size.height * 0.18,
        size.width * 0.62,
        size.height * 0.86,
        size.width + 40,
        size.height * 0.24,
      );

    final arcPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    for (final metric in arcPath.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final next = (distance + 8).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), arcPaint);
        distance += 16;
      }
    }

    // 3. Soft glowing destination nodes along the journey
    final glowPaint = Paint()
      ..color = AppColors.secondaryLight.withValues(alpha: 0.25);
    final nodePaint = Paint()..color = AppColors.secondaryLight;

    final nodes = [
      Offset(size.width * 0.18, size.height * 0.44),
      Offset(size.width * 0.82, size.height * 0.34),
      Offset(size.width * 0.74, size.height * 0.68),
    ];
    for (final pt in nodes) {
      canvas.drawCircle(pt, 12, glowPaint);
      canvas.drawCircle(pt, 4.5, nodePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PassDashPainter extends CustomPainter {
  const _PassDashPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    double x = 0;
    final y = size.height / 2;
    while (x < size.width) {
      canvas.drawLine(
        Offset(x, y),
        Offset((x + 5).clamp(0, size.width), y),
        paint,
      );
      x += 10;
    }
  }

  @override
  bool shouldRepaint(covariant _PassDashPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _VectorBarcodePainter extends CustomPainter {
  const _VectorBarcodePainter({required this.color});

  final Color color;

  static const _widths = [2.0, 1.0, 3.0, 1.5, 2.5, 1.0, 3.5, 1.5, 2.0, 1.0, 2.5, 1.5, 3.0, 1.0, 2.0];

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    double x = 0;
    for (var i = 0; i < _widths.length && x < size.width; i++) {
      final w = _widths[i];
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, 0, w, size.height),
          const Radius.circular(1),
        ),
        paint,
      );
      x += w + 3.5;
    }
  }

  @override
  bool shouldRepaint(covariant _VectorBarcodePainter oldDelegate) =>
      oldDelegate.color != color;
}

class _InputLabel extends StatelessWidget {
  const _InputLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
    );
  }
}
