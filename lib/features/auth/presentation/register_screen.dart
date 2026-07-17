import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nekopaws/core/constants/app_strings.dart';
import 'package:nekopaws/core/theme/app_colors.dart';
import 'package:nekopaws/core/theme/app_text_styles.dart';
import 'package:nekopaws/features/auth/data/repositories/auth_repository.dart';
import 'package:nekopaws/shared/widgets/neko_button.dart';
import 'package:nekopaws/shared/widgets/neko_text_field.dart';

// ============================================================
// RegisterScreen — UI Only (no auth logic yet, Tahap 2)
// ============================================================

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;

  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _onRegister() async {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isLoading = true);

      try {
        final repo = ref.read(authRepositoryProvider);
        await repo.register(
          _nameController.text,
          _emailController.text,
          _passwordController.text,
        );

        if (mounted) {
          context.go('/cats'); 
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.toString())),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          _buildDecorativeBlobs(),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: FadeTransition(
                opacity: _fadeAnim,
                child: SlideTransition(
                  position: _slideAnim,
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 24),

                        // Back button
                        IconButton(
                          onPressed: () => context.pop(),
                          icon: const Icon(
                            Icons.arrow_back_rounded,
                            color: AppColors.onSurface,
                          ),
                          padding: EdgeInsets.zero,
                          style: IconButton.styleFrom(
                            backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
                            shape: const CircleBorder(),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Brand
                        _buildBrand(),
                        const SizedBox(height: 32),

                        // Title
                        Text(
                          AppStrings.registerTitle,
                          style: AppTextStyles.headlineLgMobile,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          AppStrings.registerSubtitle,
                          style: AppTextStyles.bodyMd.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 28),

                        // Name field
                        NekoTextField(
                          label: AppStrings.nameLabel,
                          hint: AppStrings.nameHint,
                          controller: _nameController,
                          prefixIcon: const Icon(
                            Icons.person_outline_rounded,
                            color: AppColors.onSurfaceVariant,
                          ),
                          textInputAction: TextInputAction.next,
                          validator: (v) {
                            if (v == null || v.isEmpty) return 'Nama wajib diisi';
                            if (v.length < 2) return 'Nama terlalu pendek';
                            return null;
                          },
                        ),
                        const SizedBox(height: 18),

                        // Email field
                        NekoTextField(
                          label: AppStrings.emailLabel,
                          hint: AppStrings.emailHint,
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          prefixIcon: const Icon(
                            Icons.email_outlined,
                            color: AppColors.onSurfaceVariant,
                          ),
                          textInputAction: TextInputAction.next,
                          validator: (v) {
                            if (v == null || v.isEmpty) return 'Email wajib diisi';
                            if (!v.contains('@')) return 'Format email tidak valid';
                            return null;
                          },
                        ),
                        const SizedBox(height: 18),

                        // Password field
                        NekoTextField(
                          label: AppStrings.passwordLabel,
                          hint: AppStrings.passwordHint,
                          controller: _passwordController,
                          obscureText: true,
                          prefixIcon: const Icon(
                            Icons.lock_outline_rounded,
                            color: AppColors.onSurfaceVariant,
                          ),
                          textInputAction: TextInputAction.next,
                          validator: (v) {
                            if (v == null || v.isEmpty) return 'Kata sandi wajib diisi';
                            if (v.length < 6) return 'Minimal 6 karakter';
                            return null;
                          },
                        ),
                        const SizedBox(height: 18),

                        // Confirm password field
                        NekoTextField(
                          label: AppStrings.confirmPasswordLabel,
                          hint: AppStrings.confirmPasswordHint,
                          controller: _confirmPasswordController,
                          obscureText: true,
                          prefixIcon: const Icon(
                            Icons.lock_outline_rounded,
                            color: AppColors.onSurfaceVariant,
                          ),
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _onRegister(),
                          validator: (v) {
                            if (v == null || v.isEmpty) return 'Konfirmasi kata sandi wajib diisi';
                            if (v != _passwordController.text) return 'Kata sandi tidak cocok';
                            return null;
                          },
                        ),
                        const SizedBox(height: 28),

                        // Terms notice
                        _buildTermsNotice(),
                        const SizedBox(height: 20),

                        // Register button
                        NekoButton.primary(
                          label: AppStrings.registerButton,
                          onPressed: _onRegister,
                          isLoading: _isLoading,
                        ),
                        const SizedBox(height: 24),

                        // Login link
                        Center(
                          child: RichText(
                            text: TextSpan(
                              text: AppStrings.hasAccount,
                              style: AppTextStyles.bodyMd.copyWith(
                                color: AppColors.onSurfaceVariant,
                              ),
                              children: [
                                WidgetSpan(
                                  child: GestureDetector(
                                    onTap: () => context.pop(),
                                    child: Text(
                                      AppStrings.loginLink,
                                      style: AppTextStyles.bodyMd.copyWith(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBrand() {
    return Row(
      children: [
        Image.asset(
          'assets/images/logo_nekopaws.png',
          width: 40,
          height: 40,
        ),
        const SizedBox(width: 10),
        Text(
          AppStrings.appName,
          style: AppTextStyles.appTitle.copyWith(fontSize: 24),
        ),
      ],
    );
  }

  Widget _buildTermsNotice() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 18,
            color: AppColors.primary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Dengan mendaftar, kamu menyetujui Syarat & Ketentuan serta Kebijakan Privasi Nekopaws.',
              style: AppTextStyles.bodyMd.copyWith(
                fontSize: 12,
                color: AppColors.onSurfaceVariant,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDecorativeBlobs() {
    return Stack(
      children: [
        Positioned(
          top: -30,
          right: -40,
          child: Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.tertiaryFixed.withValues(alpha: 0.3),
            ),
          ),
        ),
        Positioned(
          bottom: 80,
          left: -50,
          child: Container(
            width: 160,
            height: 160,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary.withValues(alpha: 0.04),
            ),
          ),
        ),
      ],
    );
  }
}
