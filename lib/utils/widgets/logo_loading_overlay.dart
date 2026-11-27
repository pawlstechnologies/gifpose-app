import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:giftpose/utils/theme/giftpose_colors.dart';

/// An animated branded widget displaying the GiftPose logo with a smooth
/// breathing/pulsing animation and a subtle orbiting progress indicator.
class LogoLoadingWidget extends StatefulWidget {
  final double size;
  final bool showProgressRing;
  final String? message;

  const LogoLoadingWidget({
    super.key,
    this.size = 84,
    this.showProgressRing = true,
    this.message,
  });

  @override
  State<LogoLoadingWidget> createState() => _LogoLoadingWidgetState();
}

class _LogoLoadingWidgetState extends State<LogoLoadingWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.92, end: 1.06).animate(
      CurvedAnimation(
        parent: _animController,
        curve: Curves.easeInOutCubic,
      ),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF141414) : Colors.white;
    final borderColor =
        isDark ? const Color(0xFF262626) : const Color(0xFFE5E7EB);
    final logoPath = isDark
        ? 'assets/images/brand_logo_dark.png'
        : 'assets/images/brand_logo.png';

    final double effectiveSize = widget.size.r;

    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            // Circular progress indicator ring around the logo
            if (widget.showProgressRing)
              SizedBox(
                width: effectiveSize + 22.r,
                height: effectiveSize + 22.r,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  strokeCap: StrokeCap.round,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    GiftPoseColors.primaryColor,
                  ),
                ),
              ),

            // Pulsing Logo Container
            ScaleTransition(
              scale: _pulseAnimation,
              child: Container(
                width: effectiveSize,
                height: effectiveSize,
                decoration: BoxDecoration(
                  color: cardBg,
                  shape: BoxShape.circle,
                  border: Border.all(color: borderColor, width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: GiftPoseColors.primaryColor.withValues(
                        alpha: isDark ? 0.18 : 0.12,
                      ),
                      blurRadius: 18,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                padding: EdgeInsets.all(effectiveSize * 0.22),
                child: Image.asset(
                  logoPath,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ],
        ),
        if (widget.message != null && widget.message!.isNotEmpty) ...[
          SizedBox(height: 16.h),
          Text(
            widget.message!,
            style: TextStyle(
              fontFamily: 'Urbanist',
              fontSize: 13.5.sp,
              fontWeight: FontWeight.w500,
              color: isDark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280),
              letterSpacing: -0.1,
            ),
          ),
        ],
      ],
    );
  }
}

/// A full-screen / container-covering overlay that smoothly fades in
/// when [isLoading] is true and displays the animated logo loader.
class LogoLoadingOverlay extends StatelessWidget {
  final bool isLoading;
  final Widget child;
  final String? message;
  final bool blur;

  const LogoLoadingOverlay({
    super.key,
    required this.isLoading,
    required this.child,
    this.message,
    this.blur = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      children: [
        child,
        IgnorePointer(
          ignoring: !isLoading,
          child: AnimatedOpacity(
            opacity: isLoading ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            child: blur
                ? BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                    child: Container(
                      color: isDark
                          ? const Color(0xFF050505).withValues(alpha: 0.78)
                          : Colors.white.withValues(alpha: 0.82),
                      alignment: Alignment.center,
                      child: const LogoLoadingWidget(),
                    ),
                  )
                : Container(
                    color: isDark
                        ? const Color(0xFF050505).withValues(alpha: 0.78)
                        : Colors.white.withValues(alpha: 0.82),
                    alignment: Alignment.center,
                    child: const LogoLoadingWidget(),
                  ),
          ),
        ),
      ],
    );
  }
}
