import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:giftpose/utils/localization_provider.dart';
import 'package:giftpose/utils/theme/giftpose_colors.dart';
import 'package:giftpose/utils/widgets/spacing.dart';

class TransportWidgets extends StatelessWidget {
  final String location;
  final bool? isTappedPublic;
  final Widget icon;
  final bool isTapped;
  final String title;

  const TransportWidgets({
    super.key,
    required this.icon,
    required this.title,
    required this.isTapped,
    required this.location,
    this.isTappedPublic = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryTextColor =
        isDark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280);

    return SizedBox(
      width: 58.w,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48.r,
            height: 48.r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isTapped
                  ? const Color(0xFFE8F9E5)
                  : (isDark ? const Color(0xFF1F2937) : const Color(0xFFFAFAFA)),
              border: Border.all(
                color: isTapped
                    ? GiftPoseColors.primaryColor
                    : (isDark ? const Color(0xFF374151) : const Color(0xFFE5E7EB)),
                width: 1.2.w,
              ),
            ),
            child: Center(
              child: SizedBox(
                width: 22.r,
                height: 22.r,
                child: Center(child: icon),
              ),
            ),
          ),
          YMargin(6.h),
          Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: TextStyle(
              fontFamily: 'Urbanist',
              fontSize: 11.sp,
              fontWeight: isTapped ? FontWeight.w600 : FontWeight.w400,
              color: isTapped ? GiftPoseColors.primaryColor : secondaryTextColor,
              height: 1.2,
            ),
          ),
          if (isTapped && isTappedPublic != true && location.isNotEmpty) ...[
            YMargin(4.h),
            Text(
              "$location mins".tr(context),
              textAlign: TextAlign.center,
              maxLines: 1,
              style: TextStyle(
                fontFamily: 'Urbanist',
                fontSize: 10.sp,
                fontWeight: FontWeight.w600,
                color: GiftPoseColors.primaryColor,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
