import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PremiumProCardListview extends StatelessWidget {
  final VoidCallback? onTap;

  const PremiumProCardListview({
    super.key,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        if (onTap != null) onTap!();
      },
      child: Container(
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1A0F) : const Color(0xFFFFFBEB),
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: isDark
                ? const Color(0xFFD98C00).withValues(alpha: 0.35)
                : const Color(0xFFFDE68A),
            width: 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            /// Left Accent Badge Card
            Container(
              width: 112.w,
              height: 92.h,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF2B2312) : const Color(0xFFF3E2A9),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 36.r,
                    height: 36.r,
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFFE28600).withValues(alpha: 0.22)
                          : const Color(0xFF766424),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.star_rounded,
                      color: isDark
                          ? const Color(0xFFF6D78C)
                          : const Color(0xFFEEDC9A),
                      size: 20.r,
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    "GO PRO",
                    style: TextStyle(
                      fontFamily: 'Urbanist',
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? const Color(0xFFF6D78C)
                          : const Color(0xFF766424),
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(width: 14.w),

            /// Right Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildCheckRow("Unlimited Smart Alerts", isDark),
                  SizedBox(height: 3.h),
                  _buildCheckRow("Supporter Badge", isDark),
                  SizedBox(height: 3.h),
                  _buildCheckRow("Ad-Free Browsing", isDark),
                  SizedBox(height: 8.h),

                  /// Get Premium Button
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFFE28600)
                          : const Color(0xFFE6D8BA),
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Text(
                      "Get Premium",
                      style: TextStyle(
                        fontFamily: 'Urbanist',
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : const Color(0xFF766424),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckRow(String text, bool isDark) {
    return Row(
      children: [
        Icon(
          Icons.check_circle_outline_rounded,
          color: isDark ? const Color(0xFFF6D78C) : const Color(0xFF766424),
          size: 15.r,
        ),
        SizedBox(width: 6.w),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Urbanist',
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
              color: isDark ? const Color(0xFFE5E7EB) : const Color(0xFF4A4A4A),
            ),
          ),
        ),
      ],
    );
  }
}