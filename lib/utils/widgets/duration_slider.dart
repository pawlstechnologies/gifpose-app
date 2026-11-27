import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:giftpose/screens/onboarding/viewmodels/onboarding_viewmodel.dart';
import 'package:giftpose/utils/localization_provider.dart';
import 'package:giftpose/utils/theme/giftpose_colors.dart';
import 'package:provider/provider.dart';

class DurationSlider extends StatefulWidget {
  final Function(double)? onChanged;

  const DurationSlider({super.key, this.onChanged});

  @override
  State<DurationSlider> createState() => _DurationSliderState();
}

class _DurationSliderState extends State<DurationSlider> {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final inactiveTrackColor =
        isDark ? const Color(0xFF374151) : const Color(0xFFE5E7EB);
    final labelColor =
        isDark ? const Color(0xFF9CA3AF) : const Color(0xFF9CA3AF);

    return Consumer<OnboardingViewModel>(
      builder: (context, onboardVm, child) {
        final currentMiles = onboardVm.miles.round();

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Current Miles Display (e.g. "16miles")
            Text(
              "${currentMiles}miles".tr(context),
              style: TextStyle(
                fontFamily: 'Urbanist',
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: GiftPoseColors.primaryColor,
              ),
            ),

            SizedBox(height: 12.h),

            // Custom Slider
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 5.h,
                activeTrackColor: GiftPoseColors.primaryColor,
                inactiveTrackColor: inactiveTrackColor,
                thumbColor: GiftPoseColors.primaryColor,
                overlayColor: GiftPoseColors.primaryColor.withValues(alpha: 0.15),
                thumbShape: RoundSliderThumbShape(
                  enabledThumbRadius: 10.r,
                  elevation: 2,
                ),
                trackShape: const RoundedRectSliderTrackShape(),
              ),
              child: Slider(
                min: 1,
                max: 50,
                divisions: 49,
                value: onboardVm.miles.clamp(1.0, 50.0),
                onChanged: (value) {
                  onboardVm.updateMiles(value);
                  widget.onChanged?.call(value);
                },
              ),
            ),

            SizedBox(height: 6.h),

            // Milestone Labels: 1miles, 25miles, 50miles
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 10.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "1miles".tr(context),
                    style: TextStyle(
                      fontFamily: 'Urbanist',
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w400,
                      color: labelColor,
                    ),
                  ),
                  Text(
                    "25miles".tr(context),
                    style: TextStyle(
                      fontFamily: 'Urbanist',
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w400,
                      color: labelColor,
                    ),
                  ),
                  Text(
                    "50miles".tr(context),
                    style: TextStyle(
                      fontFamily: 'Urbanist',
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w400,
                      color: labelColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}