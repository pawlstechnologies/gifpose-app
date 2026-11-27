import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:giftpose/utils/router/app_routes.dart';
import 'package:giftpose/utils/theme/theme.dart';

class PremiumProCardGridview extends StatelessWidget {
  final VoidCallback? onTap;
  const PremiumProCardGridview({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        if (onTap != null) {
          onTap!();
        } else {
          Navigator.pushNamed(context, AppRoutes.premiumSubscription);
        }
      },
      child: Container(
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF231D0E) : const Color(0xFFFFF8DB),
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: isDark
                ? const Color(0xFFD98C00).withValues(alpha: 0.45)
                : const Color(0xFFE5B84B),
            width: 1.2,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Go Pro",
                      style: TextStyle(
                        fontFamily: 'Urbanist',
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.2,
                        color: isDark
                            ? const Color(0xFFF6D78C)
                            : const Color(0xFF8A4300),
                      ),
                    ),
                    Container(
                      width: 26.r,
                      height: 26.r,
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFFE28600).withValues(alpha: 0.2)
                            : const Color(0xFFFDE68A),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.star_rounded,
                        color: const Color(0xFFE28600),
                        size: 16.r,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                _feature("Unlimited Smart Alerts", isDark),
                SizedBox(height: 5.h),
                _feature("Ad-Free Browsing", isDark),
                SizedBox(height: 5.h),
                _feature("Supporter Badge", isDark),
                SizedBox(height: 5.h),
                _feature("Priority Support", isDark),
              ],
            ),
            SizedBox(
              width: double.infinity,
              height: 36.h,
              child: ElevatedButton(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  if (onTap != null) {
                    onTap!();
                  } else {
                    Navigator.pushNamed(context, AppRoutes.premiumSubscription);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE28600),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),
                child: Text(
                  "Get Premium",
                  style: TextStyle(
                    fontFamily: 'Urbanist',
                    fontWeight: FontWeight.w600,
                    fontSize: 13.sp,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _feature(String text, bool isDark) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 4.5.r,
          height: 4.5.r,
          decoration: const BoxDecoration(
            color: Color(0xFFE28600),
            shape: BoxShape.circle,
          ),
        ),
        SizedBox(width: 6.w),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Urbanist',
              fontSize: 11.5.sp,
              fontWeight: FontWeight.w500,
              color: isDark ? const Color(0xFFE5C882) : const Color(0xFF9A5200),
              height: 1.25,
            ),
          ),
        ),
      ],
    );
  }
}