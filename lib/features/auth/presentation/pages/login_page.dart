import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_theme.dart';

const _loginHeroImage =
    'https://images.unsplash.com/photo-1518548419970-58e3b4079ab2?auto=format&fit=crop&w=1400&q=80';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.sizeOf(context).width >= 860;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: isDesktop
          ? Row(
              children: [
                // Left Cinematic Visual Panel
                Expanded(
                  flex: 6,
                  child: _CinematicVisualSide(
                    onBackHome: () => context.goNamed('landing'),
                  ),
                ),
                // Right Warm Paper Editorial Form
                Expanded(
                  flex: 5,
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(AppSpacing.xxxl),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 400),
                        child: _LoginFormBody(
                          emailController: _emailController,
                          passwordController: _passwordController,
                          obscure: _obscure,
                          onToggleObscure: () =>
                              setState(() => _obscure = !_obscure),
                          onSubmit: () => context.goNamed('destinations'),
                          onBackHome: () => context.goNamed('landing'),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            )
          : SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(
                    height: 230,
                    width: double.infinity,
                    child: _CinematicVisualSide(
                      compact: true,
                      onBackHome: () => context.goNamed('landing'),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.xl,
                      AppSpacing.xxl,
                      AppSpacing.xl,
                      AppSpacing.xxl,
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: _LoginFormBody(
                        emailController: _emailController,
                        passwordController: _passwordController,
                        obscure: _obscure,
                        onToggleObscure: () =>
                            setState(() => _obscure = !_obscure),
                        onSubmit: () => context.goNamed('destinations'),
                        onBackHome: () => context.goNamed('landing'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _CinematicVisualSide extends StatelessWidget {
  const _CinematicVisualSide({
    required this.onBackHome,
    this.compact = false,
  });

  final VoidCallback onBackHome;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        CachedNetworkImage(
          imageUrl: _loginHeroImage,
          fit: BoxFit.cover,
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
                Color(0x88161311),
                Color(0x3D161311),
                Color(0xE6161311),
              ],
            ),
          ),
        ),
        SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.all(compact ? AppSpacing.xl : AppSpacing.xxxl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    InkWell(
                      onTap: onBackHome,
                      child: Image.asset(
                        'assets/branding/vistara_logo_white.png',
                        height: compact ? 24 : 28,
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
                if (!compact) ...[
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 24,
                        height: 2.5,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'VISTARA NUSANTARA',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.8,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text.rich(
                    TextSpan(
                      style: AppTypography.displaySection(
                        isDesktop: true,
                        color: Colors.white,
                      ),
                      children: [
                        const TextSpan(text: 'Setiap perjalanan\n'),
                        TextSpan(
                          text: 'dimulai dari satu langkah.',
                          style: AppTypography.sectionAccent(
                            isDesktop: true,
                            color: const Color(0xFFFF9670),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _LoginFormBody extends StatelessWidget {
  const _LoginFormBody({
    required this.emailController,
    required this.passwordController,
    required this.obscure,
    required this.onToggleObscure,
    required this.onSubmit,
    required this.onBackHome,
  });

  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool obscure;
  final VoidCallback onToggleObscure;
  final VoidCallback onSubmit;
  final VoidCallback onBackHome;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('MASUK AKUN', style: AppTypography.eyebrow),
        const SizedBox(height: AppSpacing.sm),
        Text.rich(
          TextSpan(
            style: AppTypography.displaySection(isDesktop: false),
            children: [
              const TextSpan(text: 'Selamat '),
              TextSpan(
                text: 'datang kembali.',
                style: AppTypography.sectionAccent(isDesktop: false),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Masuk untuk menyimpan destinasi favorit dan mengelola jadwal reservasimu.',
          style: textTheme.bodyMedium,
        ),
        const SizedBox(height: AppSpacing.xxl),
        TextField(
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            labelText: 'Email',
            hintText: 'user4@community.test',
            prefixIcon: Icon(Icons.mail_outline_rounded, size: 20),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        TextField(
          controller: passwordController,
          obscureText: obscure,
          onSubmitted: (_) => onSubmit(),
          decoration: InputDecoration(
            labelText: 'Password',
            prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
            suffixIcon: IconButton(
              onPressed: onToggleObscure,
              icon: Icon(
                obscure
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                size: 20,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        FilledButton.icon(
          onPressed: onSubmit,
          icon: const Icon(Icons.arrow_forward_rounded, size: 18),
          iconAlignment: IconAlignment.end,
          label: const Text('Masuk'),
        ),
        const SizedBox(height: AppSpacing.md),
        TextButton(
          onPressed: onBackHome,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.textSecondary,
          ),
          child: const Text('Kembali ke Beranda'),
        ),
      ],
    );
  }
}
