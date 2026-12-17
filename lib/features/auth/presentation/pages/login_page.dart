import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_theme.dart';
import '../providers/auth_provider.dart';

const _loginHeroImage =
    'https://images.unsplash.com/photo-1518548419970-58e3b4079ab2?auto=format&fit=crop&w=1400&q=80';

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
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() {
    ref.read(authProvider.notifier).login(email: _emailController.text);

    final target = widget.redirectTo;
    if (target != null && target.startsWith('/')) {
      context.go(target);
      return;
    }
    context.goNamed('destinations');
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.sizeOf(context).width >= 860;
    final requiresLoginForReservation = widget.redirectTo != null;

    final formCard = Container(
      padding: EdgeInsets.all(isDesktop ? AppSpacing.xxl : AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkCanvas.withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isDesktop) ...[
            Align(
              alignment: Alignment.centerLeft,
              child: Image.asset(
                'assets/branding/vistara_logo.png',
                height: 28,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
          ],
          Text(
            'Masuk ke Akunmu',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.6,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Simpan destinasi favorit dan kelola jadwal kunjunganmu dengan mudah.',
            style: Theme.of(context).textTheme.bodyMedium,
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
          const SizedBox(height: AppSpacing.xl),
          TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Email atau username',
              hintText: 'user4@community.test',
              prefixIcon: Icon(Icons.mail_outline_rounded, size: 20),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          TextField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            onSubmitted: (_) => _handleLogin(),
            decoration: InputDecoration(
              labelText: 'Password',
              prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
              suffixIcon: IconButton(
                tooltip: _obscurePassword ? 'Tampilkan' : 'Sembunyikan',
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
          FilledButton.icon(
            onPressed: _handleLogin,
            icon: const Icon(Icons.arrow_forward_rounded, size: 18),
            iconAlignment: IconAlignment.end,
            label: const Text('Masuk'),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextButton(
            onPressed: () => context.goNamed('landing'),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.textSecondary,
            ),
            child: const Text('Kembali ke Beranda'),
          ),
        ],
      ),
    );

    if (isDesktop) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Row(
          children: [
            // Left Scenic Travel Panel
            Expanded(
              flex: 6,
              child: _DesktopScenicPanel(
                onBackHome: () => context.goNamed('landing'),
              ),
            ),
            // Right Clean Form Panel
            Expanded(
              flex: 5,
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.xxxl),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: formCard,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    // Mobile Layout: Curved Travel Sky Blue Header + Clean Floating White Form Card
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.primary, AppColors.primaryGradientEnd],
                ),
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(28),
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          InkWell(
                            onTap: () => context.goNamed('landing'),
                            child: Image.asset(
                              'assets/branding/vistara_logo_white.png',
                              height: 26,
                              fit: BoxFit.contain,
                            ),
                          ),
                          const Spacer(),
                          TextButton.icon(
                            onPressed: () => context.goNamed('landing'),
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.white,
                            ),
                            icon: const Icon(
                              Icons.arrow_back_rounded,
                              size: 17,
                            ),
                            label: const Text('Beranda'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      const Text.rich(
                        TextSpan(
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.7,
                            height: 1.15,
                            color: Colors.white,
                          ),
                          children: [
                            TextSpan(text: 'Jelajah '),
                            TextSpan(
                              text: 'Nusantara,\n',
                              style: TextStyle(color: AppColors.secondaryLight),
                            ),
                            TextSpan(text: 'mulai dari sini.'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: formCard,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DesktopScenicPanel extends StatelessWidget {
  const _DesktopScenicPanel({required this.onBackHome});

  final VoidCallback onBackHome;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        CachedNetworkImage(
          imageUrl: _loginHeroImage,
          fit: BoxFit.cover,
          filterQuality: FilterQuality.medium,
          placeholder: (_, _) => Container(color: AppColors.darkCanvas),
          errorWidget: (_, _, _) => Container(color: AppColors.darkCanvas),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0.0, 0.45, 1.0],
              colors: [
                Color(0x990B1324),
                Color(0x450B1324),
                Color(0xEB0B1324),
              ],
            ),
          ),
        ),
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xxxl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    InkWell(
                      onTap: onBackHome,
                      child: Image.asset(
                        'assets/branding/vistara_logo_white.png',
                        height: 30,
                        fit: BoxFit.contain,
                      ),
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: onBackHome,
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.arrow_back_rounded, size: 17),
                      label: const Text('Beranda'),
                    ),
                  ],
                ),
                const Spacer(),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.darkCanvas.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.25),
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.location_on_rounded,
                            size: 14,
                            color: AppColors.secondaryLight,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Pulau Padar · Labuan Bajo, NTT',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                const Text.rich(
                  TextSpan(
                    style: TextStyle(
                      fontSize: 42,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1.3,
                      height: 1.1,
                      color: Colors.white,
                    ),
                    children: [
                      TextSpan(text: 'Jelajah '),
                      TextSpan(
                        text: 'Nusantara,\n',
                        style: TextStyle(color: AppColors.secondaryLight),
                      ),
                      TextSpan(text: 'mulai dari sini.'),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Text(
                    'Akses riwayat reservasi, simpan destinasi impian, dan jadwalkan perjalananmu kapan saja.',
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.6,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
