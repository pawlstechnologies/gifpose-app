import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:giftpose/screens/onboarding/viewmodels/onboarding_viewmodel.dart';
import 'package:giftpose/services/database/database_service.dart';
import 'package:giftpose/utils/locator.dart';
import 'package:giftpose/utils/theme/giftpose_colors.dart';
import 'package:giftpose/utils/widgets/giftpose_button.dart';
import 'package:giftpose/utils/widgets/spacing.dart';
import 'package:giftpose/utils/localization_provider.dart';
import 'package:provider/provider.dart';

class NotificationIntervalOption {
  final String key;
  final String title;
  final String subtitle;
  final IconData icon;

  const NotificationIntervalOption({
    required this.key,
    required this.title,
    required this.subtitle,
    required this.icon,
  });
}

class NotificationIntervalView extends StatefulWidget {
  final bool fromSettings;

  const NotificationIntervalView({
    super.key,
    this.fromSettings = false,
  });

  @override
  State<NotificationIntervalView> createState() =>
      _NotificationIntervalViewState();
}

class _NotificationIntervalViewState extends State<NotificationIntervalView> {
  late String _selectedOption;
  bool _isSaving = false;

  final List<NotificationIntervalOption> _options = const [
    NotificationIntervalOption(
      key: 'instant',
      title: 'Instant (Default)',
      subtitle: 'Get notified immediately as each new gift is posted',
      icon: Icons.bolt_rounded,
    ),
    NotificationIntervalOption(
      key: 'hourly',
      title: 'Hourly',
      subtitle: 'Receive a digest of new gifts once every hour',
      icon: Icons.access_time_rounded,
    ),
    NotificationIntervalOption(
      key: '6_hourly',
      title: '6 hourly',
      subtitle: 'Receive a digest of new gifts every 6 hours',
      icon: Icons.hourglass_top_rounded,
    ),
    NotificationIntervalOption(
      key: '12_hourly',
      title: '12 hourly',
      subtitle: 'Receive a digest of new gifts twice a day',
      icon: Icons.schedule_rounded,
    ),
    NotificationIntervalOption(
      key: 'daily',
      title: 'Daily',
      subtitle: 'Receive a single daily summary of all new gifts',
      icon: Icons.today_rounded,
    ),
  ];

  @override
  void initState() {
    super.initState();
    final db = serviceLocator<DatabaseService>();
    _selectedOption = db.getNotificationFrequency();
    if (!_options.any((o) => o.key == _selectedOption)) {
      _selectedOption = 'instant';
    }
  }

  Future<void> _handleContinue() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);

    HapticFeedback.mediumImpact();
    final vm = context.read<OnboardingViewModel>();
    await vm.saveAndSubmitFrequency(
      context: context,
      frequency: _selectedOption,
      fromSettings: widget.fromSettings,
    );

    if (mounted) {
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (widget.fromSettings)
                    IconButton(
                      icon: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 20.r,
                        color: theme.textTheme.bodyLarge?.color,
                      ),
                      onPressed: () => Navigator.pop(context),
                    )
                  else
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 5.h,
                      ),
                      decoration: BoxDecoration(
                        color: GiftPoseColors.primaryColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: Text(
                        "Notifications".tr(context),
                        style: TextStyle(
                          fontFamily: 'Urbanist',
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w700,
                          color: GiftPoseColors.primaryColor,
                        ),
                      ),
                    ),
                  if (!widget.fromSettings)
                    TextButton(
                      onPressed: _handleContinue,
                      child: Text(
                        "Skip".tr(context),
                        style: TextStyle(
                          fontFamily: 'Urbanist',
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: theme.hintColor,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    YMargin(12.h),

                    // Bell icon badge
                    Container(
                      width: 52.r,
                      height: 52.r,
                      decoration: BoxDecoration(
                        color: GiftPoseColors.primaryColor.withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Icon(
                          Icons.notifications_active_rounded,
                          size: 26.r,
                          color: GiftPoseColors.primaryColor,
                        ),
                      ),
                    ),

                    YMargin(16.h),

                    // Title
                    Text(
                      "How often do you want to get notified?".tr(context),
                      style: TextStyle(
                        fontFamily: 'Urbanist',
                        fontSize: 24.sp,
                        fontWeight: FontWeight.w800,
                        color: theme.textTheme.bodyLarge?.color,
                        height: 1.25,
                      ),
                    ),

                    YMargin(8.h),

                    // Subtitle
                    Text(
                      "Choose how frequently you'd like to receive gift alerts near you. You can adjust this anytime in Settings."
                          .tr(context),
                      style: TextStyle(
                        fontFamily: 'Urbanist',
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                        color: theme.hintColor,
                        height: 1.4,
                      ),
                    ),

                    YMargin(24.h),

                    // Interval options list
                    ...List.generate(_options.length, (index) {
                      final option = _options[index];
                      final isSelected = _selectedOption == option.key;

                      return Padding(
                        padding: EdgeInsets.only(bottom: 12.h),
                        child: InkWell(
                          onTap: () {
                            HapticFeedback.lightImpact();
                            setState(() {
                              _selectedOption = option.key;
                            });
                          },
                          borderRadius: BorderRadius.circular(16.r),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 14.h,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? (isDark
                                      ? GiftPoseColors.primaryColor.withOpacity(0.15)
                                      : GiftPoseColors.primaryColor.withOpacity(0.06))
                                  : (isDark ? const Color(0xFF1E222A) : Colors.white),
                              borderRadius: BorderRadius.circular(16.r),
                              border: Border.all(
                                color: isSelected
                                    ? GiftPoseColors.primaryColor
                                    : (isDark
                                        ? const Color(0xFF2E3440)
                                        : const Color(0xFFE8ECF4)),
                                width: isSelected ? 1.8 : 1.0,
                              ),
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: GiftPoseColors.primaryColor.withOpacity(0.12),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Row(
                              children: [
                                // Option Icon
                                Container(
                                  width: 40.r,
                                  height: 40.r,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? GiftPoseColors.primaryColor.withOpacity(0.15)
                                        : (isDark
                                            ? Colors.white.withOpacity(0.05)
                                            : Colors.grey.shade100),
                                    borderRadius: BorderRadius.circular(10.r),
                                  ),
                                  child: Icon(
                                    option.icon,
                                    size: 20.r,
                                    color: isSelected
                                        ? GiftPoseColors.primaryColor
                                        : theme.hintColor,
                                  ),
                                ),

                                XMargin(14.w),

                                // Texts
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        option.title.tr(context),
                                        style: TextStyle(
                                          fontFamily: 'Urbanist',
                                          fontSize: 15.5.sp,
                                          fontWeight: isSelected
                                              ? FontWeight.w700
                                              : FontWeight.w600,
                                          color: isSelected
                                              ? (isDark
                                                  ? Colors.white
                                                  : GiftPoseColors.primaryColor)
                                              : theme.textTheme.bodyLarge?.color,
                                        ),
                                      ),
                                      YMargin(3.h),
                                      Text(
                                        option.subtitle.tr(context),
                                        style: TextStyle(
                                          fontFamily: 'Urbanist',
                                          fontSize: 12.5.sp,
                                          fontWeight: FontWeight.w400,
                                          color: theme.hintColor,
                                          height: 1.25,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                XMargin(10.w),

                                // Radio indicator
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  width: 22.r,
                                  height: 22.r,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isSelected
                                          ? GiftPoseColors.primaryColor
                                          : theme.hintColor.withOpacity(0.4),
                                      width: isSelected ? 6.r : 1.5,
                                    ),
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),

                    YMargin(20.h),
                  ],
                ),
              ),
            ),

            // Bottom CTA
            Container(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 14.h),
              decoration: BoxDecoration(
                color: theme.scaffoldBackgroundColor,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: GiftPoseButton(
                title: _isSaving
                    ? "Saving...".tr(context)
                    : (widget.fromSettings
                        ? "Save Changes".tr(context)
                        : "Continue".tr(context)),
                height: 52.h,
                borderRadius: 14.r,
                fontSize: 16.sp,
                backgroundColor: GiftPoseColors.primaryColor,
                textColor: Colors.white,
                onTap: _isSaving ? () {} : _handleContinue,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
