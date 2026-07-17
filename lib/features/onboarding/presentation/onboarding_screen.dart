import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nekopaws/core/constants/app_strings.dart';
import 'package:nekopaws/core/router/app_router.dart';
import 'package:nekopaws/core/services/prefs_service.dart';
import 'package:nekopaws/core/theme/app_colors.dart';
import 'package:nekopaws/core/theme/app_text_styles.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'widgets/onboarding_page.dart';

// ============================================================
// OnboardingScreen — 3-slide walkthrough
// Matches Stitch "Onboarding (Final Logo)" layout:
// - Logo + Skip in header
// - Full-screen illustration with floating finance-style cards
// - Dot pill indicator at bottom
// - Circular FAB arrow for navigation
// ============================================================

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  final _pageController = PageController();
  int _currentPage = 0;

  late AnimationController _contentFadeController;

  @override
  void initState() {
    super.initState();
    _contentFadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _contentFadeController.forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _contentFadeController.dispose();
    super.dispose();
  }

  void _onNext() {
    if (_currentPage < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
      );
    } else {
      _navigateToLogin();
    }
  }

  void _navigateToLogin() async {
    // Simpan flag onboarding selesai ke SharedPreferences
    await PrefsService.instance.setOnboardingDone();
    if (mounted) context.go(AppRouter.loginRoute);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Header: Logo + Skip
            _buildHeader(),

            // PageView slides
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                children: [
                  OnboardingPage(
                    title: AppStrings.onboarding1Title,
                    description: AppStrings.onboarding1Desc,
                    illustration: _buildSlide1Illustration(),
                  ),
                  OnboardingPage(
                    title: AppStrings.onboarding2Title,
                    description: AppStrings.onboarding2Desc,
                    illustration: _buildSlide2Illustration(),
                    illustrationBackground:
                        AppColors.surfaceContainerLow,
                  ),
                  OnboardingPage(
                    title: AppStrings.onboarding3Title,
                    description: AppStrings.onboarding3Desc,
                    illustration: _buildSlide3Illustration(),
                    illustrationBackground:
                        AppColors.tertiaryFixed.withValues(alpha: 0.3),
                  ),
                ],
              ),
            ),

            // Footer: Dots + Navigation
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Logo
          Row(
            children: [
              Image.asset(
                'assets/images/logo_nekopaws.png',
                width: 36,
                height: 36,
                fit: BoxFit.contain,
              ),
              const SizedBox(width: 8),
              Text(
                AppStrings.appName,
                style: AppTextStyles.titleMd.copyWith(
                  color: AppColors.primary,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          // Skip button
          if (_currentPage < 2)
            TextButton(
              onPressed: _navigateToLogin,
              style: TextButton.styleFrom(
                foregroundColor: context.onSurfaceVariantColor,
                backgroundColor:
                    AppColors.surfaceContainer.withValues(alpha: 0.6),
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 8),
                shape: const StadiumBorder(),
              ),
              child: Text(
                AppStrings.skipButton,
                style: AppTextStyles.labelMd.copyWith(
                  color: context.onSurfaceVariantColor,
                ),
              ),
            )
          else
            const SizedBox(width: 72),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    final isLast = _currentPage == 2;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
      child: Column(
        children: [
          // Dot indicators
          SmoothPageIndicator(
            controller: _pageController,
            count: 3,
            effect: const ExpandingDotsEffect(
              activeDotColor: AppColors.primary,
              dotColor: AppColors.outlineVariant,
              dotHeight: 6,
              dotWidth: 6,
              expansionFactor: 5,
              spacing: 6,
            ),
          ),
          const SizedBox(height: 20),

          // Step label + FAB navigation
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'STEP 0${_currentPage + 1}',
                    style: AppTextStyles.labelSm.copyWith(
                      color: AppColors.outline,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isLast
                        ? AppStrings.getStartedButton
                        : AppStrings.nextButton,
                    style: AppTextStyles.headlineLgMobile.copyWith(
                      fontSize: 20,
                      color: context.onSurfaceColor,
                    ),
                  ),
                ],
              ),

              // Circular arrow button
              GestureDetector(
                onTap: _onNext,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: isLast
                        ? AppColors.secondaryContainer
                        : AppColors.primary,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---- Slide 1 Illustration: Finance-style cards over cat photo ----
  Widget _buildSlide1Illustration() {
    return Stack(
      children: [
        // Central cat photo in circle
        Center(
          child: Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 4),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/images/logo_nekopaws.png',
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),

        // Floating card: Health Log (top-right)
        const Positioned(
          top: 24,
          right: 16,
          child: _FloatingCard(
            icon: Icons.vaccines_outlined,
            iconColor: AppColors.primary,
            title: 'Riwayat',
            value: 'Vaksin Rabies',
            badge: 'Selesai',
            badgeColor: AppColors.statusHealthy,
          ),
        ),

        // Floating card: Feeding (bottom-left)
        const Positioned(
          bottom: 48,
          left: 12,
          child: _FloatingProgressCard(
            label: 'Jadwal Makan',
            progress: 0.75,
            subtitle: 'Berikutnya: 18:00 WIB',
          ),
        ),

        // Floating card: Weight (middle-left, rotated)
        Positioned(
          top: 100,
          left: 20,
          child: Transform.rotate(
            angle: -0.1,
            child: const _FloatingStatCard(
              label: 'Berat Badan',
              value: '4.2',
              unit: 'kg',
              trend: '+2%',
            ),
          ),
        ),
      ],
    );
  }

  // ---- Slide 2 Illustration: Community map ----
  Widget _buildSlide2Illustration() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Image.asset(
        'assets/images/onboarding_community.jpg',
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      ),
    );
  }

  // ---- Slide 3 Illustration: Adoption cards ----
  Widget _buildSlide3Illustration() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Image.asset(
        'assets/images/onboarding_adoption.jpg',
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      ),
    );
  }
}

// ---- Helper Widgets for Slide 1 Floating Cards ----

class _FloatingCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String value;
  final String badge;
  final Color badgeColor;

  const _FloatingCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.value,
    required this.badge,
    required this.badgeColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 140,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: context.onSurfaceColor.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 16),
              const SizedBox(width: 4),
              Text(
                title.toUpperCase(),
                style: AppTextStyles.labelSm.copyWith(
                  color: iconColor,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(value, style: AppTextStyles.titleMd),
          const SizedBox(height: 2),
          Text(
            badge,
            style: AppTextStyles.labelSm.copyWith(color: badgeColor),
          ),
        ],
      ),
    );
  }
}

class _FloatingProgressCard extends StatelessWidget {
  final String label;
  final double progress;
  final String subtitle;

  const _FloatingProgressCard({
    required this.label,
    required this.progress,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 158,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: context.onSurfaceColor.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: AppTextStyles.labelMd.copyWith(
                  color: AppColors.secondary,
                ),
              ),
              const Icon(Icons.restaurant, color: AppColors.secondary, size: 14),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: AppColors.surfaceVariant,
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppColors.secondary),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: AppTextStyles.labelSm,
          ),
        ],
      ),
    );
  }
}

class _FloatingStatCard extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final String trend;

  const _FloatingStatCard({
    required this.label,
    required this.value,
    required this.unit,
    required this.trend,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 110,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.onSecondaryFixed,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: context.onSurfaceColor.withValues(alpha: 0.15),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.labelSm.copyWith(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 10,
            ),
          ),
          const SizedBox(height: 2),
          RichText(
            text: TextSpan(
              text: value,
              style: AppTextStyles.headlineLgMobile.copyWith(
                fontSize: 22,
                color: Colors.white,
              ),
              children: [
                TextSpan(
                  text: ' $unit',
                  style: AppTextStyles.bodyMd.copyWith(color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              const Icon(Icons.trending_up, color: Colors.greenAccent, size: 12),
              const SizedBox(width: 2),
              Text(
                trend,
                style: AppTextStyles.labelSm.copyWith(
                  color: Colors.greenAccent,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
