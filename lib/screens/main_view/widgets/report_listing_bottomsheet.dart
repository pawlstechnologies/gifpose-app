import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:giftpose/screens/main_view/viewmodels/dashboard_viewmodel.dart';
import 'package:giftpose/screens/onboarding/models/get_report_listing_reponse.dart';
import 'package:giftpose/utils/localization_provider.dart';
import 'package:giftpose/utils/theme/giftpose_colors.dart';
import 'package:giftpose/utils/widgets/giftpose_button.dart';
import 'package:provider/provider.dart';

class ReportListingBottomsheet extends StatefulWidget {
  final String id;
  const ReportListingBottomsheet({super.key, required this.id});

  @override
  State<ReportListingBottomsheet> createState() =>
      _ReportListingBottomsheetState();
}

class _ReportListingBottomsheetState extends State<ReportListingBottomsheet> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vm = context.read<DashboardViewmodel>();
      if (vm.fetchReportListResponse.data?.data == null ||
          vm.fetchReportListResponse.data!.data.isEmpty) {
        vm.fetchReportList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryTextColor = isDark ? Colors.white : const Color(0xFF1F2937);
    final secondaryTextColor =
        isDark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280);
    final borderColor =
        isDark ? const Color(0xFF374151) : const Color(0xFFE5E7EB);

    return Consumer<DashboardViewmodel>(
      builder: (context, vm, child) {
        final reportReasons = vm.fetchReportListResponse.data?.data ?? [];

        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
          ),
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Close "X" button
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    Navigator.pop(context);
                  },
                  icon: Icon(
                    Icons.close,
                    size: 22.r,
                    color: secondaryTextColor,
                  ),
                ),
              ),

              SizedBox(height: 8.h),

              // Soft-pink circular badge with red exclamation icon
              Container(
                width: 80.r,
                height: 80.r,
                decoration: const BoxDecoration(
                  color: Color(0xFFFEECEC),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Icon(
                    Icons.error_outline_rounded,
                    color: Color(0xFFEF4444),
                    size: 38,
                  ),
                ),
              ),

              SizedBox(height: 18.h),

              // Title
              Text(
                "Report listing".tr(context),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Urbanist',
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: primaryTextColor,
                ),
              ),

              SizedBox(height: 6.h),

              // Subtitle
              Text(
                "Are you sure you want to report this listing as prohibited".tr(context),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Urbanist',
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w400,
                  color: secondaryTextColor,
                ),
              ),

              SizedBox(height: 28.h),

              // Report Button
              GiftPoseButton(
                title: "Report".tr(context),
                backgroundColor: GiftPoseColors.primaryColor,
                textColor: Colors.white,
                onTap: () async {
                  HapticFeedback.heavyImpact();

                  // Open dialog to select reason
                  final dynamic selectedValue = await showDialog(
                    context: context,
                    builder: (dialogContext) {
                      return Dialog(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        backgroundColor:
                            Theme.of(dialogContext).scaffoldBackgroundColor,
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            vertical: 20.h,
                            horizontal: 16.w,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                "Select a Reason".tr(dialogContext),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Urbanist',
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w600,
                                  color: primaryTextColor,
                                ),
                              ),
                              SizedBox(height: 16.h),
                              if (reportReasons.isEmpty)
                                const Padding(
                                  padding: EdgeInsets.all(16.0),
                                  child: Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                )
                              else
                                ...List.generate(reportReasons.length, (index) {
                                  final option = reportReasons[index];
                                  return InkWell(
                                    onTap: () {
                                      HapticFeedback.lightImpact();
                                      Navigator.pop(dialogContext, option);
                                    },
                                    child: Container(
                                      width: double.infinity,
                                      padding: EdgeInsets.symmetric(vertical: 12.h),
                                      decoration: BoxDecoration(
                                        border: Border(
                                          bottom: BorderSide(
                                            color: borderColor,
                                            width: index == reportReasons.length - 1 ? 0 : 0.8,
                                          ),
                                        ),
                                      ),
                                      child: Text(
                                        option.label,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontFamily: 'Urbanist',
                                          fontSize: 13.5.sp,
                                          fontWeight: FontWeight.w500,
                                          color: primaryTextColor,
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                            ],
                          ),
                        ),
                      );
                    },
                  );

                  if (selectedValue != null && context.mounted) {
                    final String reason = selectedValue is Datum
                        ? selectedValue.label
                        : selectedValue.toString();
                    Navigator.pop(context, reason);
                  }
                },
              ),

              SizedBox(height: 12.h),

              // Cancel Button
              GiftPoseButton(
                title: "Cancel".tr(context),
                buttonType: GiftPoseButtonType.border,
                borderColor: borderColor,
                backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                textColor: primaryTextColor,
                onTap: () {
                  HapticFeedback.heavyImpact();
                  Navigator.pop(context);
                },
              ),

              SizedBox(height: 16.h),
            ],
          ),
        );
      },
    );
  }
}