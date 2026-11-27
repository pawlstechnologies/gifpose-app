import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:giftpose/screens/main_view/viewmodels/dashboard_viewmodel.dart';
import 'package:giftpose/utils/localization_provider.dart';
import 'package:giftpose/utils/theme/giftpose_text_style.dart';
import 'package:giftpose/utils/widgets/Giftpose_basescafold.dart';
import 'package:giftpose/utils/widgets/giftpose_button.dart';
import 'package:giftpose/utils/widgets/spacing.dart';
import 'package:provider/provider.dart';

class DeleteAccountPage extends StatefulWidget {
  const DeleteAccountPage({super.key});

  @override
  State<DeleteAccountPage> createState() => _DeleteAccountPageState();
}

class _DeleteAccountPageState extends State<DeleteAccountPage> {
  final TextEditingController _feedbackController = TextEditingController();
  bool _isSubmitted = false;

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Consumer<DashboardViewmodel>(
      builder: (context, vm, child) {
        return GiftPoseBaseScaffold(
          showAppBar: false,
          includeVerticalPadding: false,
          includeHorizontalPadding: true,
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          builder: (size) {
            return SafeArea(
              child: _isSubmitted
                  ? _buildRequestReceivedView(context, vm, isDark)
                  : _buildDeleteFormView(context, vm, isDark),
            );
          },
        );
      },
    );
  }

  /// State 1: Delete Account Form View (iPhone 16 Pro - 243.png)
  Widget _buildDeleteFormView(
    BuildContext context,
    DashboardViewmodel vm,
    bool isDark,
  ) {
    final textColor = isDark ? Colors.white : const Color(0xFF111827);
    final subTextColor =
        isDark ? const Color(0xFFA1A2AE) : const Color(0xFF4B5563);
    final surfaceColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final borderColor =
        isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE5E7EB);

    final rawName = (vm.currentUser?.user?.fullname.trim().isNotEmpty ?? false)
        ? vm.currentUser!.user!.fullname.trim()
        : ((vm.currentUser?.user?.username.trim().isNotEmpty ?? false)
            ? vm.currentUser!.user!.username.trim()
            : "John");
    final firstName = rawName.split(RegExp(r'\s+')).first;

    return Column(
      children: [
        const YMargin(8),
        // App Bar Header
        SizedBox(
          height: 44.h,
          child: Row(
            children: [
              InkWell(
                onTap: () {
                  HapticFeedback.lightImpact();
                  Navigator.pop(context);
                },
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.centerLeft,
                  child: Icon(
                    Icons.chevron_left,
                    size: 28,
                    color: textColor,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  "Delete Account".tr(context),
                  textAlign: TextAlign.center,
                  style: GiftPoseTextStyle.normal(
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w500,
                    color: textColor,
                  ),
                ),
              ),
              const SizedBox(width: 36),
            ],
          ),
        ),

        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                YMargin(14.h),

                // Headline
                Text(
                  "We're sorry to see you go.".tr(context),
                  style: GiftPoseTextStyle.large(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
                YMargin(6.h),
                Text(
                  "Before we proceed, please be aware of the following:"
                      .tr(context),
                  style: GiftPoseTextStyle.small(
                    fontSize: 13.5.sp,
                    fontWeight: FontWeight.w400,
                    color: subTextColor,
                  ),
                ),

                YMargin(20.h),
                Text(
                  "${'Hi'.tr(context)} $firstName,",
                  style: GiftPoseTextStyle.medium(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w500,
                    color: textColor,
                  ),
                ),

                YMargin(18.h),

                // Warning Card Container
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 18.h,
                  ),
                  decoration: BoxDecoration(
                    color: surfaceColor,
                    borderRadius: BorderRadius.circular(14.r),
                    border: Border.all(
                      color: borderColor,
                      width: 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      // Item 1: Reuse email warning
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.warning_rounded,
                            color: const Color(0xFFC62828),
                            size: 22.r,
                          ),
                          XMargin(12.w),
                          Expanded(
                            child: Text(
                              "You cannot reuse your email or phone number for a new account."
                                  .tr(context),
                              style: GiftPoseTextStyle.small(
                                fontSize: 12.5.sp,
                                fontWeight: FontWeight.w400,
                                color: textColor,
                              ).copyWith(height: 1.4),
                            ),
                          ),
                        ],
                      ),

                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        child: Divider(
                          height: 1,
                          color: borderColor,
                        ),
                      ),

                      // Item 2: Permanent deletion warning
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.delete_forever_rounded,
                            color: const Color(0xFFC62828),
                            size: 22.r,
                          ),
                          XMargin(12.w),
                          Expanded(
                            child: Text(
                              "Account deletion is permanent, and we cannot reactivate your account or recover data once it's deleted."
                                  .tr(context),
                              style: GiftPoseTextStyle.small(
                                fontSize: 12.5.sp,
                                fontWeight: FontWeight.w400,
                                color: textColor,
                              ).copyWith(height: 1.4),
                            ),
                          ),
                        ],
                      ),

                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        child: Divider(
                          height: 1,
                          color: borderColor,
                        ),
                      ),

                      // Item 3: 14 days hold
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.access_time_filled_rounded,
                            color: const Color(0xFFE6A100),
                            size: 22.r,
                          ),
                          XMargin(12.w),
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                style: GiftPoseTextStyle.small(
                                  fontSize: 12.5.sp,
                                  fontWeight: FontWeight.w400,
                                  color: textColor,
                                ).copyWith(height: 1.4),
                                children: [
                                  TextSpan(
                                    text:
                                        "Your request will be placed on hold for "
                                            .tr(context),
                                  ),
                                  TextSpan(
                                    text: "14 days".tr(context),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  TextSpan(
                                    text: ", in case you changed your mind."
                                        .tr(context),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                YMargin(24.h),

                // Feedback Section Title
                Text(
                  "Feedback".tr(context),
                  style: GiftPoseTextStyle.normal(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
                YMargin(6.h),
                Text(
                  "We appreciate any feedback you're willing to share about your decision, as it helps us improve."
                      .tr(context),
                  style: GiftPoseTextStyle.small(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w400,
                    color: subTextColor,
                  ).copyWith(height: 1.4),
                ),

                YMargin(16.h),
                Text(
                  "Kindly provide your feedback here:".tr(context),
                  style: GiftPoseTextStyle.small(
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w500,
                    color: textColor,
                  ),
                ),

                YMargin(8.h),

                // Multiline Input Field
                Container(
                  height: 112.h,
                  decoration: BoxDecoration(
                    color: surfaceColor,
                    borderRadius: BorderRadius.circular(10.r),
                    border: Border.all(
                      color: borderColor,
                      width: 1,
                    ),
                  ),
                  child: TextField(
                    controller: _feedbackController,
                    maxLines: 4,
                    style: GiftPoseTextStyle.small(
                      fontSize: 13.5.sp,
                      color: textColor,
                    ),
                    decoration: InputDecoration(
                      hintText: "Your thoughts...".tr(context),
                      hintStyle: GiftPoseTextStyle.small(
                        fontSize: 13.5.sp,
                        color: isDark
                            ? const Color(0xFFA1A2AE)
                            : const Color(0xFF9CA3AF),
                      ),
                      contentPadding: EdgeInsets.all(14.r),
                      border: InputBorder.none,
                    ),
                  ),
                ),

                YMargin(20.h),

                Text(
                  "Best Regards,".tr(context),
                  style: GiftPoseTextStyle.small(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w400,
                    color: subTextColor,
                  ),
                ),
                const YMargin(2),
                Text(
                  "GiftPose Support Team".tr(context),
                  style: GiftPoseTextStyle.small(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),

                YMargin(26.h),

                // Submit Button
                GiftPoseButton(
                  title: "Submit".tr(context),
                  borderRadius: 10.r,
                  height: 48.h,
                  onTap: () {
                    HapticFeedback.heavyImpact();
                    vm.requestAccountDeletion(
                      feedback: _feedbackController.text,
                    );
                    setState(() {
                      _isSubmitted = true;
                    });
                  },
                ),

                YMargin(12.h),

                // Cancel Button matching iPhone 16 Pro - 243.png
                SizedBox(
                  width: double.infinity,
                  height: 48.h,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                        color: borderColor,
                        width: 1,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                    ),
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      Navigator.pop(context);
                    },
                    child: Text(
                      "Cancel".tr(context),
                      style: GiftPoseTextStyle.normal(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w500,
                        color: textColor,
                      ),
                    ),
                  ),
                ),

                YMargin(28.h),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// State 2: Request Received View (iPhone 16 Pro - 244.png)
  Widget _buildRequestReceivedView(
    BuildContext context,
    DashboardViewmodel vm,
    bool isDark,
  ) {
    final textColor = isDark ? Colors.white : const Color(0xFF111827);
    final subTextColor =
        isDark ? const Color(0xFFA1A2AE) : const Color(0xFF6B7280);

    return Column(
      children: [
        Expanded(
          child: Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Soft Pale Yellow-Green Circle Checkmark Icon
                  Container(
                    width: 68.r,
                    height: 68.r,
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF2D2E18)
                          : const Color(0xFFF7F6BE),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Icon(
                        Icons.check_rounded,
                        color: isDark
                            ? const Color(0xFFA3B83B)
                            : const Color(0xFF7B8B28),
                        size: 30.r,
                      ),
                    ),
                  ),

                  YMargin(22.h),

                  Text(
                    "Request Recieved".tr(context),
                    textAlign: TextAlign.center,
                    style: GiftPoseTextStyle.large(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                  ),

                  YMargin(10.h),

                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12.w),
                    child: Text(
                      "Your request has been received. Please allow for 14 days for the completion of your request."
                          .tr(context),
                      textAlign: TextAlign.center,
                      style: GiftPoseTextStyle.small(
                        fontSize: 13.5.sp,
                        fontWeight: FontWeight.w400,
                        color: subTextColor,
                      ).copyWith(height: 1.45),
                    ),
                  ),

                  YMargin(28.h),

                  GiftPoseButton(
                    title: "Done".tr(context),
                    borderRadius: 10.r,
                    height: 48.h,
                    onTap: () {
                      HapticFeedback.heavyImpact();
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
