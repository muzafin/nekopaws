import 'package:flutter/material.dart';
import 'package:nekopaws/core/theme/app_colors.dart';
import 'package:nekopaws/core/theme/app_text_styles.dart';

// ============================================================
// OnboardingPage — Single slide widget for OnboardingScreen
// Matches Stitch "Onboarding (Final Logo)" design
// ============================================================

class OnboardingPage extends StatelessWidget {
  final String title;
  final String description;
  final Widget illustration;
  final Color? illustrationBackground;

  const OnboardingPage({
    super.key,
    required this.title,
    required this.description,
    required this.illustration,
    this.illustrationBackground,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),

          // Illustration area — aspect ratio square
          _buildIllustrationCard(context),

          const SizedBox(height: 32),

          // Content
          Text(
            title,
            style: AppTextStyles.headlineLgMobile.copyWith(
              color: context.scaffoldColor,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            description,
            style: AppTextStyles.bodyLg.copyWith(
              color: context.onSurfaceVariantColor,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIllustrationCard(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: AspectRatio(
        aspectRatio: 1.0,
        child: Container(
          decoration: BoxDecoration(
            color: illustrationBackground ?? AppColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Stack(
            children: [
              // Subtle dot pattern background
              Positioned.fill(
                child: CustomPaint(
                  painter: _DotPatternPainter(
                    color: AppColors.primary.withValues(alpha: 0.04),
                  ),
                ),
              ),
              // Illustration content
              illustration,
            ],
          ),
        ),
      ),
    );
  }
}

class _DotPatternPainter extends CustomPainter {
  final Color color;
  _DotPatternPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    const spacing = 20.0;
    const radius = 1.5;
    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
