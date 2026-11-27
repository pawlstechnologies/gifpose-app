import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:giftpose/services/secure_storage/secure_storage.dart';
import 'package:giftpose/utils/constants/storage_keys.dart';
import 'package:giftpose/utils/localization_provider.dart';
import 'package:giftpose/utils/string_util_method.dart';

import 'package:giftpose/gen/assets.gen.dart';
import 'package:giftpose/screens/main_view/viewmodels/dashboard_viewmodel.dart';
import 'package:giftpose/screens/main_view/views/notification_alert.dart';
import 'package:giftpose/screens/onboarding/views/notification_interval_view.dart';
import 'package:giftpose/screens/onboarding/views/postcode_view.dart';
import 'package:giftpose/services/database/database_service.dart';
import 'package:giftpose/utils/locator.dart';
import 'package:giftpose/utils/router/app_routes.dart';
import 'package:giftpose/utils/theme/giftpose_colors.dart';
import 'package:giftpose/utils/theme/theme.dart';
import 'package:giftpose/utils/widgets/Giftpose_basescafold.dart';
import 'package:giftpose/utils/widgets/duration_slider.dart';
import 'package:giftpose/utils/widgets/giftpose_switch.dart';
import 'package:giftpose/utils/widgets/premium_card.dart';
import 'package:giftpose/utils/widgets/spacing.dart';
import 'package:giftpose/screens/authentication/repo/authentication_repo.dart';
import 'package:provider/provider.dart';

class SettingsView extends StatefulWidget {
  SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  bool push = true;
  bool _isSignedIn = false;
  final SecureStorageService _secureStorageService =
      serviceLocator<SecureStorageService>();

  @override
  void initState() {
    super.initState();
    _checkSignInStatus();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final viewModel = context.read<DashboardViewmodel>();
      viewModel.checkCurrentUser();
      viewModel.fetchSubscriptionList();
      viewModel.fetchCurrentSubscription();
    });
  }

  Future<void> _checkSignInStatus() async {
    final token = await _secureStorageService.read(
      key: StorageKeys.accessToken,
    );
    if (mounted) {
      setState(() {
        _isSignedIn = token != null && token.isNotEmpty;
      });
    }
  }

  String _getFormattedPeriodEnd(DashboardViewmodel viewModel) {
    final rawDate =
        viewModel.currentSubscriptionResponse?.data?.currentPeriodEnd;
    if (rawDate == null || rawDate.trim().isEmpty) return "";
    try {
      final parsed = DateTime.tryParse(rawDate);
      if (parsed != null) {
        return DateFormat("MMM yyyy").format(parsed);
      }
    } catch (_) {}
    return rawDate;
  }

  String _getFrequencyLabel(String key) {
    switch (key) {
      case 'hourly':
        return 'Hourly';
      case '6_hourly':
        return '6 hourly';
      case '12_hourly':
        return '12 hourly';
      case 'daily':
        return 'Daily';
      case 'instant':
      default:
        return 'Instant (Default)';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<DashboardViewmodel>(
      builder: (context, viewModel, child) {
        final isUserSignedIn =
            _isSignedIn || (viewModel.currentUser?.user != null);
        final user = viewModel.currentUser?.user;
        String displayName = "User";
        if (user != null) {
          if (user.fullname.isNotEmpty) {
            displayName = user.fullname;
          } else if (user.username.isNotEmpty) {
            displayName = user.username;
          }
        }

        return GiftPoseBaseScaffold(
          includeHorizontalPadding: true,

          showAppBar: false,
          includeVerticalPadding: false,
          centerTitle: true,

          builder: (size) {
            final isDark = Theme.of(context).brightness == Brightness.dark;
            return SafeArea(
              child: ListView(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      InkWell(
                        onTap: () {
                          HapticFeedback.heavyImpact();
                          Navigator.pop(context);
                        },
                        child: Container(
                          width: 50,
                          height: 40,

                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Assets.icons.back.svg(
                              color: Theme.of(
                                context,
                              ).textTheme.bodyLarge?.color,
                            ),
                          ),
                        ),
                      ),
                      Text(
                        "Settings".tr(context),
                        textAlign: TextAlign.center,

                        style: GiftPoseTextStyle.normal(
                          fontWeight: FontWeight.w500,
                        ),
                      ),

                      const SizedBox(width: 50, height: 40),
                    ],
                  ),

                  // Top Banner 1: Account Successfully Restored
                  if (viewModel.showAccountRestoredBanner) ...[
                    Container(
                      margin: EdgeInsets.only(bottom: 16.h),
                      padding: EdgeInsets.symmetric(
                        horizontal: 14.w,
                        vertical: 10.h,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(12.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 28.r,
                            height: 28.r,
                            decoration: const BoxDecoration(
                              color: Color(0xFF39D11F),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.check_rounded,
                              color: Colors.white,
                              size: 18.r,
                            ),
                          ),
                          XMargin(10.w),
                          Expanded(
                            child: Text(
                              "Account successfully restored".tr(context),
                              style: GiftPoseTextStyle.small(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                color: Theme.of(
                                  context,
                                ).textTheme.bodyLarge?.color,
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: () {
                              viewModel.dismissAccountRestoredBanner();
                            },
                            child: Padding(
                              padding: EdgeInsets.all(4.r),
                              child: const Icon(
                                Icons.close_rounded,
                                size: 20,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // Top Banner 2: Account Deletion Pending
                  if (viewModel.isAccountDeletionPending) ...[
                    Container(
                      margin: EdgeInsets.only(bottom: 20.h),
                      padding: EdgeInsets.all(16.r),
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? const Color(0xFF3D1E1E)
                            : const Color(0xFFFFEBEB),
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? const Color(0xFF7A2E2E)
                              : const Color(0xFFFFC1C1),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.warning_rounded,
                                color: const Color(0xFFC62828),
                                size: 24.r,
                              ),
                              XMargin(8.w),
                              Text(
                                "Account Deletion Pending".tr(context),
                                style: GiftPoseTextStyle.medium(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFFC62828),
                                ),
                              ),
                            ],
                          ),
                          YMargin(6.h),
                          RichText(
                            text: TextSpan(
                              style: GiftPoseTextStyle.small(
                                fontSize: 13.sp,
                                color:
                                    Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? Colors.grey.shade300
                                    : Colors.grey.shade800,
                              ),
                              children: [
                                TextSpan(
                                  text:
                                      "Your account will be permanently deleted in "
                                          .tr(context),
                                ),
                                TextSpan(
                                  text:
                                      "${viewModel.deletionDaysRemaining} days."
                                          .tr(context),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          YMargin(14.h),
                          SizedBox(
                            width: double.infinity,
                            height: 44.h,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFC62828),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10.r),
                                ),
                              ),
                              onPressed: () {
                                HapticFeedback.heavyImpact();
                                viewModel.restoreAccount();
                              },
                              child: Text(
                                "Restore My Account".tr(context),
                                style: TextStyle(
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  if (isUserSignedIn) ...[
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.pushNamed(
                          context,
                          AppRoutes.profileScreen,
                        );
                      },
                      child: Column(
                        children: [
                          Center(
                            child: Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                color: isDark
                                    ? const Color(0xFF1E1E1E)
                                    : const Color(0xFFE5ECF9),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: GiftPoseColors.primaryColor
                                      .withValues(alpha: 0.3),
                                  width: 2,
                                ),
                              ),
                              child: Center(
                                child: (displayName.isNotEmpty)
                                    ? Text(
                                        getInitials(displayName),
                                        style: TextStyle(
                                          fontFamily: 'Urbanist',
                                          fontSize: 26.sp,
                                          fontWeight: FontWeight.w600,
                                          color: isDark
                                              ? Colors.white
                                              : GiftPoseColors.primaryColor,
                                        ),
                                      )
                                    : Icon(
                                        Icons.person,
                                        size: 40,
                                        color: isDark
                                            ? Colors.white
                                            : const Color(0xFF334237),
                                      ),
                              ),
                            ),
                          ),
                          YMargin(5),
                          Text(
                            displayName,
                            textAlign: TextAlign.center,
                            style: GiftPoseTextStyle.small(
                              fontWeight: FontWeight.w600,
                              color:
                                  Theme.of(context).textTheme.bodyLarge?.color,
                            ),
                          ),
                          YMargin(2),
                          Text(
                            user?.email ?? "",
                            textAlign: TextAlign.center,
                            style: GiftPoseTextStyle.small(
                              color:
                                  Theme.of(context).textTheme.bodyLarge?.color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                    // Guest User centered avatar
                    Center(
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF1E1E1E)
                              : const Color(0xFFE5ECF9),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: GiftPoseColors.primaryColor
                                .withValues(alpha: 0.3),
                            width: 2,
                          ),
                        ),
                        child: Icon(
                          Icons.person,
                          size: 40,
                          color: isDark
                              ? Colors.white
                              : const Color(0xFF334237),
                        ),
                      ),
                    ),
                    YMargin(5),
                    Text(
                      "Guest User".tr(context),
                      textAlign: TextAlign.center,
                      style: GiftPoseTextStyle.small(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                      ),
                    ),
                    YMargin(14),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                HapticFeedback.heavyImpact();
                                Navigator.pushNamed(
                                  context,
                                  AppRoutes.siginInPage,
                                ).then((value) {
                                  _checkSignInStatus();
                                });
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF24B550),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                "Log In".tr(context),
                                style: GiftPoseTextStyle.small(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          const XMargin(12),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                HapticFeedback.heavyImpact();
                                Navigator.pushNamed(
                                  context,
                                  AppRoutes.createAccountPage,
                                ).then((value) {
                                  _checkSignInStatus();
                                });
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF24B550),
                                side: const BorderSide(
                                  color: Color(0xFF24B550),
                                  width: 1.5,
                                ),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                "Create Account".tr(context),
                                style: GiftPoseTextStyle.small(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF24B550),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  YMargin(16),
                  (isUserSignedIn && viewModel.isSubscribed)
                      ? InkWell(
                          onTap: () {
                            HapticFeedback.heavyImpact();
                            Navigator.pushNamed(
                              context,
                              AppRoutes.premiumSubscription,
                            );
                          },
                          child: PremiumMemberCard(
                            activeUntil: _getFormattedPeriodEnd(viewModel),
                          ),
                        )
                      : InkWell(
                          onTap: () {
                            HapticFeedback.heavyImpact();
                            Navigator.pushNamed(
                              context,
                              AppRoutes.premiumSubscription,
                            );
                          },
                          child: PremiumUpgradeCard(isSettings: true),
                        ),

                  if (isUserSignedIn) ...[
                    const YMargin(16),
                    Text(
                      "My Activity".tr(context),
                      style: GiftPoseTextStyle.small(
                        color: Theme.of(context).textTheme.bodyMedium?.color,
                      ),
                    ),
                    const YMargin(10),
                    Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).scaffoldBackgroundColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Theme.of(context).dividerColor,
                          width: 1,
                        ),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: ListTile(
                          onTap: () {
                            HapticFeedback.heavyImpact();
                            Navigator.pushNamed(
                              context,
                              AppRoutes.myDonations,
                            );
                          },
                          contentPadding: const EdgeInsets.all(14),
                          leading: const Icon(
                            Icons.volunteer_activism_outlined,
                            color: Color(0xFF24B550),
                            size: 24,
                          ),
                          title: Text(
                            "My Donations".tr(context),
                            style: GiftPoseTextStyle.small(
                              color: Theme.of(context).textTheme.bodyLarge?.color,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4.0),
                            child: Text(
                              "View, edit and manage your posted items".tr(context),
                              style: GiftPoseTextStyle.small(
                                color: Theme.of(context).textTheme.bodyMedium?.color,
                              ),
                            ),
                          ),
                          trailing: Assets.icons.foward.svg(),
                        ),
                      ),
                    ),
                  ],

                  YMargin(16),
                  Text(
                    "Location".tr(context),

                    style: GiftPoseTextStyle.small(
                      color: Theme.of(context).textTheme.bodyMedium?.color,
                    ),
                  ),
                  YMargin(10),

                  Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Theme.of(context).dividerColor,
                        width: 1,
                      ),
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: ListTile(
                        onTap: () {
                          HapticFeedback.heavyImpact();
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  PostcodeScreen(fromDashboard: true),
                            ),
                          );
                        },
                        contentPadding: EdgeInsets.all(14),
                        leading: Assets.icons.location.svg(),
                        title: Text(
                          "Current Location".tr(context),

                          style: GiftPoseTextStyle.small(
                            color: Theme.of(context).textTheme.bodyLarge?.color,
                          ),
                        ),
                        subtitle: Padding(
                          padding: EdgeInsets.only(top: 8.0),
                          child: Text(
                            viewModel
                                    .fetchItemsNearMeResponse
                                    .data
                                    ?.userLocation
                                    .city ??
                                "",

                            style: GiftPoseTextStyle.small(
                              color: Theme.of(
                                context,
                              ).textTheme.bodyMedium?.color,
                            ),
                          ),
                        ),
                        trailing: Assets.icons.foward.svg(),
                      ),
                    ),
                  ),
                  YMargin(25),

                  InkWell(
                    onTap: () {
                      HapticFeedback.heavyImpact();
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              PostcodeScreen(fromDashboard: true),
                        ),
                      );
                    },
                    child: Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).scaffoldBackgroundColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Theme.of(context).dividerColor,
                          width: 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            "How far are you willing to travel?".tr(context),
                            textAlign: TextAlign.center,

                            style: GiftPoseTextStyle.medium(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          YMargin(14),
                          DurationSlider(),
                        ],
                      ),
                    ),
                  ),
                  YMargin(23),
                  Text(
                    "Notifications".tr(context),

                    style: GiftPoseTextStyle.small(
                      color: Theme.of(context).textTheme.bodyMedium?.color,
                    ),
                  ),
                  YMargin(10),

                  Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Theme.of(context).dividerColor,
                        width: 1,
                      ),
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: Column(
                        children: [
                          ListTile(
                            onTap: () {
                              HapticFeedback.heavyImpact();
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => NotificationAlert(),
                                ),
                              );
                            },
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            leading: Assets.icons.notificationIcon.svg(),
                            title: Text(
                              "Gift Notifications".tr(context),

                              style: GiftPoseTextStyle.small(
                                color: Theme.of(
                                  context,
                                ).textTheme.bodyLarge?.color,
                              ),
                            ),

                            trailing: Assets.icons.foward.svg(),
                          ),
                          Divider(color: Theme.of(context).dividerColor),
                          ListTile(
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),

                            leading: Assets.icons.notificationIcon.svg(),
                            title: Text(
                              "Push Notifications".tr(context),

                              style: GiftPoseTextStyle.small(
                                color: Theme.of(
                                  context,
                                ).textTheme.bodyLarge?.color,
                              ),
                            ),
                            trailing: GiftPoseSwitch(
                              value: push,
                              onChanged: (bool value) {
                                push = !push;
                                setState(() {});
                              },
                            ),
                          ),
                          Divider(color: Theme.of(context).dividerColor),
                          ListTile(
                            onTap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const NotificationIntervalView(fromSettings: true),
                                ),
                              );
                              setState(() {});
                            },
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            leading: Icon(
                              Icons.schedule_rounded,
                              size: 22.r,
                              color: GiftPoseColors.primaryColor,
                            ),
                            title: Text(
                              "Notification Frequency".tr(context),
                              style: GiftPoseTextStyle.small(
                                color: Theme.of(context).textTheme.bodyLarge?.color,
                              ),
                            ),
                            subtitle: Text(
                              _getFrequencyLabel(serviceLocator<DatabaseService>().getNotificationFrequency()).tr(context),
                              style: TextStyle(
                                fontFamily: 'Urbanist',
                                fontSize: 12.sp,
                                color: Theme.of(context).hintColor,
                              ),
                            ),
                            trailing: Assets.icons.foward.svg(),
                          ),
                        ],
                      ),
                    ),
                  ),
                  YMargin(25),

                  Text(
                    "App Settings".tr(context),

                    style: GiftPoseTextStyle.small(
                      color: Theme.of(context).textTheme.bodyMedium?.color,
                    ),
                  ),
                  YMargin(10),

                  Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Theme.of(context).dividerColor,
                        width: 1,
                      ),
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: Column(
                        children: [
                          ListTile(
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            leading: Assets.icons.darkmode.svg(),
                            title: Text(
                              "Dark Mode".tr(context),

                              style: GiftPoseTextStyle.small(
                                color: Theme.of(
                                  context,
                                ).textTheme.bodyLarge?.color,
                              ),
                            ),
                            trailing: GiftPoseSwitch(
                              value: viewModel.isDarkMode,
                              onChanged: (bool value) {
                                viewModel.toggleTheme(context);
                              },
                            ),
                          ),
                          Divider(color: Theme.of(context).dividerColor),
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            child: InkWell(
                              onTap: () {
                                HapticFeedback.heavyImpact();
                                Navigator.pushNamed(
                                  context,
                                  AppRoutes.languagePage,
                                );
                              },
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Assets.icons.language.svg(),
                                      XMargin(15),
                                      Text(
                                        "Language".tr(context),

                                        style: GiftPoseTextStyle.small(
                                          color: Theme.of(
                                            context,
                                          ).textTheme.bodyLarge?.color,
                                        ),
                                      ),
                                    ],
                                  ),

                                  Row(
                                    children: [
                                      Text(
                                        "English".tr(context),

                                        style: GiftPoseTextStyle.small(
                                          color: Theme.of(
                                            context,
                                          ).textTheme.bodyLarge?.color,
                                        ),
                                      ),
                                      XMargin(8),
                                      Assets.icons.foward.svg(),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          YMargin(10),
                          Divider(color: Theme.of(context).dividerColor),
                          ListTile(
                            onTap: () {
                              HapticFeedback.heavyImpact();
                              Navigator.pushNamed(
                                context,
                                AppRoutes.premiumSubscription,
                              );
                            },

                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            leading: Assets.icons.ads.svg(),
                            title: Text(
                              "Remove ads".tr(context),

                              style: GiftPoseTextStyle.small(
                                color: Theme.of(
                                  context,
                                ).textTheme.bodyLarge?.color,
                              ),
                            ),
                            trailing: Assets.icons.foward.svg(),
                          ),
                        ],
                      ),
                    ),
                  ),
                  YMargin(25),
                  Text(
                    "Support".tr(context),

                    style: GiftPoseTextStyle.small(
                      color: Theme.of(context).textTheme.bodyMedium?.color,
                    ),
                  ),
                  YMargin(10),

                  Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Theme.of(context).dividerColor,
                        width: 1,
                      ),
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: Column(
                        children: [
                          ListTile(
                            onTap: () {
                              HapticFeedback.heavyImpact();
                              Navigator.pushNamed(
                                context,
                                AppRoutes.helpCenter,
                              );
                            },

                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            leading: Assets.icons.helpcentre.svg(),
                            title: Text(
                              "Help Center".tr(context),

                              style: GiftPoseTextStyle.small(
                                color: Theme.of(
                                  context,
                                ).textTheme.bodyLarge?.color,
                              ),
                            ),
                            trailing: Assets.icons.foward.svg(),
                          ),
                          Divider(color: Theme.of(context).dividerColor),
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                            child: InkWell(
                              onTap: () {
                                HapticFeedback.heavyImpact();
                                Navigator.pushNamed(
                                  context,
                                  AppRoutes.aboutPage,
                                );
                              },
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Assets.icons.about.svg(),
                                      XMargin(15),
                                      Text(
                                        "About GiftPose".tr(context),

                                        style: GiftPoseTextStyle.small(
                                          color: Theme.of(
                                            context,
                                          ).textTheme.bodyLarge?.color,
                                        ),
                                      ),
                                    ],
                                  ),

                                  Row(
                                    children: [
                                      Text(
                                        "v1.0.0".tr(context),

                                        style: GiftPoseTextStyle.small(
                                          color: Theme.of(
                                            context,
                                          ).textTheme.bodyLarge?.color,
                                        ),
                                      ),
                                      XMargin(8),
                                      Assets.icons.foward.svg(),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (isUserSignedIn) ...[
                    YMargin(24),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          HapticFeedback.heavyImpact();
                          Future.microtask(() async {
                            try {
                              final authRepo =
                                  serviceLocator<AuthenticationRepo>();
                              await authRepo.logout();
                            } catch (_) {}
                            final secureStorageService =
                                serviceLocator<SecureStorageService>();
                            await secureStorageService.delete(
                              key: StorageKeys.accessToken,
                            );
                            if (context.mounted) {
                              context.read<DashboardViewmodel>().clearUser();
                              Navigator.pushNamedAndRemoveUntil(
                                context,
                                AppRoutes.dashboard,
                                (route) => false,
                              );
                            }
                          });
                        },
                        icon: const Icon(
                          Icons.logout_rounded,
                          color: Color(0xFFE53935),
                          size: 20,
                        ),
                        label: Text(
                          "Log Out".tr(context),
                          style: GiftPoseTextStyle.medium(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFFE53935),
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFE53935),
                          side: const BorderSide(
                            color: Color(0xFFE53935),
                            width: 1.5,
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                    if (!viewModel.isAccountDeletionPending) ...[
                      YMargin(20),
                      Center(
                        child: GestureDetector(
                          onTap: () {
                            HapticFeedback.lightImpact();
                            Navigator.pushNamed(
                              context,
                              AppRoutes.deleteAccountPage,
                            );
                          },
                          behavior: HitTestBehavior.opaque,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 6,
                              horizontal: 12,
                            ),
                            child: Text(
                              "Delete account".tr(context),
                              style: GiftPoseTextStyle.small(
                                fontSize: 11,
                                fontWeight: FontWeight.w400,
                                color: isDark
                                    ? const Color(0xFF6B7280)
                                    : const Color(0xFF9CA3AF),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                  YMargin(60),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
