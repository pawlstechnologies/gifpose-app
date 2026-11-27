import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:giftpose/screens/main_view/viewmodels/dashboard_viewmodel.dart';
import 'package:giftpose/screens/main_view/views/details_page.dart';
import 'package:giftpose/screens/onboarding/models/notification_response.dart';
import 'package:giftpose/screens/onboarding/views/notification_interval_view.dart';
import 'package:giftpose/services/database/database_service.dart';
import 'package:giftpose/utils/localization_provider.dart';
import 'package:giftpose/utils/locator.dart';
import 'package:giftpose/utils/network_data_response.dart';
import 'package:giftpose/utils/theme/giftpose_colors.dart';
import 'package:giftpose/utils/widgets/Giftpose_basescafold.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

DateTime _dateOnlyLocal(DateTime dt) {
  final local = dt.toLocal();
  return DateTime(local.year, local.month, local.day);
}

class _NotificationSection {
  _NotificationSection(this.title, this.items);
  final String title;
  final List<Notifications> items;
}

List<_NotificationSection> _groupNotificationsByFrequency(
  BuildContext context,
  List<Notifications> notifications,
  String frequency,
) {
  if (notifications.isEmpty) return [];

  final sorted = List<Notifications>.from(notifications)
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final yesterday = today.subtract(const Duration(days: 1));

  final sections = <_NotificationSection>[];
  final locale = Localizations.localeOf(context).toString();
  final timeFormat = DateFormat.jm(locale);
  final dateFormat = DateFormat.yMMMd(locale);

  switch (frequency) {
    case 'hourly': {
      final Map<String, List<Notifications>> groups = {};

      for (final n in sorted) {
        final local = n.createdAt.toLocal();
        final datePart = DateTime(local.year, local.month, local.day);
        final startHour = DateTime(local.year, local.month, local.day, local.hour);
        final endHour = startHour.add(const Duration(hours: 1));

        String datePrefix;
        if (datePart == today) {
          final hourDiff = now.hour - local.hour;
          if (hourDiff == 0) {
            datePrefix = "This Hour".tr(context);
          } else if (hourDiff == 1) {
            datePrefix = "1 Hour Ago".tr(context);
          } else {
            datePrefix = "Today".tr(context);
          }
        } else if (datePart == yesterday) {
          datePrefix = "Yesterday".tr(context);
        } else {
          datePrefix = dateFormat.format(datePart);
        }

        final groupKey = "$datePrefix • ${timeFormat.format(startHour)} - ${timeFormat.format(endHour)}";
        groups.putIfAbsent(groupKey, () => []).add(n);
      }

      for (final entry in groups.entries) {
        final count = entry.value.length;
        final title = count > 1
            ? "${entry.key} ($count gifts)"
            : entry.key;
        sections.add(_NotificationSection(title, entry.value));
      }
      break;
    }

    case '6_hourly': {
      final Map<String, List<Notifications>> groups = {};

      for (final n in sorted) {
        final local = n.createdAt.toLocal();
        final datePart = DateTime(local.year, local.month, local.day);
        final hour = local.hour;

        String windowName;
        if (hour < 6) {
          windowName = "Night (12 AM - 6 AM)".tr(context);
        } else if (hour < 12) {
          windowName = "Morning (6 AM - 12 PM)".tr(context);
        } else if (hour < 18) {
          windowName = "Afternoon (12 PM - 6 PM)".tr(context);
        } else {
          windowName = "Evening (6 PM - 12 AM)".tr(context);
        }

        String datePrefix;
        if (datePart == today) {
          datePrefix = "Today".tr(context);
        } else if (datePart == yesterday) {
          datePrefix = "Yesterday".tr(context);
        } else {
          datePrefix = dateFormat.format(datePart);
        }

        final groupKey = "$datePrefix • $windowName";
        groups.putIfAbsent(groupKey, () => []).add(n);
      }

      for (final entry in groups.entries) {
        final count = entry.value.length;
        final title = count > 1
            ? "${entry.key} ($count gifts)"
            : entry.key;
        sections.add(_NotificationSection(title, entry.value));
      }
      break;
    }

    case '12_hourly': {
      final Map<String, List<Notifications>> groups = {};

      for (final n in sorted) {
        final local = n.createdAt.toLocal();
        final datePart = DateTime(local.year, local.month, local.day);
        final hour = local.hour;

        String windowName = hour < 12
            ? "Morning / Midday (12 AM - 12 PM)".tr(context)
            : "Afternoon / Evening (12 PM - 12 AM)".tr(context);

        String datePrefix;
        if (datePart == today) {
          datePrefix = "Today".tr(context);
        } else if (datePart == yesterday) {
          datePrefix = "Yesterday".tr(context);
        } else {
          datePrefix = dateFormat.format(datePart);
        }

        final groupKey = "$datePrefix • $windowName";
        groups.putIfAbsent(groupKey, () => []).add(n);
      }

      for (final entry in groups.entries) {
        final count = entry.value.length;
        final title = count > 1
            ? "${entry.key} ($count gifts)"
            : entry.key;
        sections.add(_NotificationSection(title, entry.value));
      }
      break;
    }

    case 'daily': {
      final Map<DateTime, List<Notifications>> groups = {};
      for (final n in sorted) {
        final d = _dateOnlyLocal(n.createdAt);
        groups.putIfAbsent(d, () => []).add(n);
      }

      final dates = groups.keys.toList()..sort((a, b) => b.compareTo(a));
      for (final d in dates) {
        final items = groups[d]!;
        String title;
        if (d == today) {
          title = "Today's Gifts (${items.length})".tr(context);
        } else if (d == yesterday) {
          title = "Yesterday's Gifts (${items.length})".tr(context);
        } else {
          title = "${dateFormat.format(d)} (${items.length} gifts)";
        }
        sections.add(_NotificationSection(title, items));
      }
      break;
    }

    case 'instant':
    default: {
      return _groupNotificationsByDate(context, notifications);
    }
  }

  return sections;
}

List<_NotificationSection> _groupNotificationsByDate(
  BuildContext context,
  List<Notifications> notifications,
) {
  if (notifications.isEmpty) return [];

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final yesterday = today.subtract(const Duration(days: 1));

  final sorted = List<Notifications>.from(notifications)
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  final todayItems = <Notifications>[];
  final yesterdayItems = <Notifications>[];
  final older = <DateTime, List<Notifications>>{};

  for (final n in sorted) {
    final d = _dateOnlyLocal(n.createdAt);
    if (d == today) {
      todayItems.add(n);
    } else if (d == yesterday) {
      yesterdayItems.add(n);
    } else {
      older.putIfAbsent(d, () => []).add(n);
    }
  }

  final sections = <_NotificationSection>[];
  if (todayItems.isNotEmpty) {
    sections.add(_NotificationSection('Today'.tr(context), todayItems));
  }
  if (yesterdayItems.isNotEmpty) {
    sections.add(_NotificationSection('Yesterday'.tr(context), yesterdayItems));
  }

  final locale = Localizations.localeOf(context).toString();
  final dateFormat = DateFormat.yMMMd(locale);
  final olderDates = older.keys.toList()..sort((a, b) => b.compareTo(a));
  for (final d in olderDates) {
    sections.add(_NotificationSection(dateFormat.format(d), older[d]!));
  }

  return sections;
}

class NotificationView extends StatefulWidget {
  const NotificationView({super.key});

  @override
  State<NotificationView> createState() => _NotificationViewState();
}

class _NotificationViewState extends State<NotificationView> {
  String _currentFrequency = 'instant';

  @override
  void initState() {
    super.initState();
    _currentFrequency = serviceLocator<DatabaseService>().getNotificationFrequency();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<DashboardViewmodel>().fetchNotification();
    });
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
        return 'Instant';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryTextColor = isDark ? Colors.white : const Color(0xFF1F2937);
    final secondaryTextColor =
        isDark ? const Color(0xFF9CA3AF) : const Color(0xFF8C8C8C);
    final borderColor =
        isDark ? const Color(0xFF262626) : const Color(0xFFF0F0F0);

    return Consumer<DashboardViewmodel>(
      builder: (context, vm, child) {
        return GiftPoseBaseScaffold(
          includeHorizontalPadding: false,
          showAppBar: false,
          includeVerticalPadding: false,
          hasGradient: false,
          builder: (size) {
            final notifications =
                vm.fetchNotificationResponse.data?.data.notifications ?? [];

            return SafeArea(
              child: Column(
                children: [
                  // --- App Bar ---
                  Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: () {
                            HapticFeedback.lightImpact();
                            Navigator.pop(context);
                          },
                          icon: Icon(
                            Icons.arrow_back_ios_new,
                            size: 20.r,
                            color: primaryTextColor,
                          ),
                        ),
                        Text(
                          "Notification".tr(context),
                          style: TextStyle(
                            fontFamily: 'Urbanist',
                            fontSize: 17.sp,
                            fontWeight: FontWeight.w600,
                            color: primaryTextColor,
                          ),
                        ),
                        if ((vm.fetchNotificationResponse.data?.data.unreadCount ?? 0) > 0)
                          TextButton(
                            onPressed: () {
                              HapticFeedback.selectionClick();
                              vm.markAllNotificationsRead();
                            },
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.symmetric(horizontal: 6.w),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Text(
                              "Mark all read".tr(context),
                              style: TextStyle(
                                fontFamily: 'Urbanist',
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF24B550),
                              ),
                            ),
                          )
                        else
                          SizedBox(width: 48.w),
                      ],
                    ),
                  ),

                  // --- Frequency Selector Pill ---
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 4.h),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        InkWell(
                          onTap: () async {
                            HapticFeedback.lightImpact();
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const NotificationIntervalView(fromSettings: true),
                              ),
                            );
                            if (mounted) {
                              setState(() {
                                _currentFrequency = serviceLocator<DatabaseService>().getNotificationFrequency();
                              });
                            }
                          },
                          borderRadius: BorderRadius.circular(20.r),
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                            decoration: BoxDecoration(
                              color: GiftPoseColors.primaryColor.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(20.r),
                              border: Border.all(
                                color: GiftPoseColors.primaryColor.withValues(alpha: 0.25),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.schedule_rounded,
                                  size: 14.r,
                                  color: GiftPoseColors.primaryColor,
                                ),
                                SizedBox(width: 5.w),
                                Text(
                                  "Interval: ${_getFrequencyLabel(_currentFrequency)}".tr(context),
                                  style: TextStyle(
                                    fontFamily: 'Urbanist',
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w700,
                                    color: GiftPoseColors.primaryColor,
                                  ),
                                ),
                                SizedBox(width: 3.w),
                                Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 16.r,
                                  color: GiftPoseColors.primaryColor,
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (notifications.isNotEmpty)
                          Text(
                            "${notifications.length} ${notifications.length == 1 ? 'alert' : 'alerts'}".tr(context),
                            style: TextStyle(
                              fontFamily: 'Urbanist',
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w500,
                              color: secondaryTextColor,
                            ),
                          ),
                      ],
                    ),
                  ),

                  // --- Body ---
                  Expanded(
                    child: Builder(
                      builder: (context) {
                        if (vm.fetchNotificationResponse.status ==
                            Status.LOADING) {
                          return Center(
                            child: CircularProgressIndicator(
                              color: GiftPoseColors.primaryColor,
                              strokeWidth: 2,
                            ),
                          );
                        }

                        if (notifications.isEmpty) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.notifications_none_rounded,
                                  size: 48.r,
                                  color: secondaryTextColor,
                                ),
                                SizedBox(height: 12.h),
                                Text(
                                  'No notifications'.tr(context),
                                  style: TextStyle(
                                    fontFamily: 'Urbanist',
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w500,
                                    color: secondaryTextColor,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        final sections =
                            _groupNotificationsByFrequency(context, notifications, _currentFrequency);
                        final location = vm.fetchItemsNearMeResponse.data
                            ?.userLocation.city;

                        return ListView.builder(
                          physics: const BouncingScrollPhysics(),
                          padding: EdgeInsets.symmetric(
                              horizontal: 20.w, vertical: 12.h),
                          itemCount: sections.length,
                          itemBuilder: (context, sIndex) {
                            final section = sections[sIndex];

                            return Container(
                              margin: EdgeInsets.only(bottom: 16.h),
                              padding: EdgeInsets.symmetric(
                                horizontal: 14.w,
                                vertical: 12.h,
                              ),
                              decoration: BoxDecoration(
                                color: isDark ? const Color(0xFF141414) : Colors.white,
                                borderRadius: BorderRadius.circular(16.r),
                                border: Border.all(
                                  color: isDark ? const Color(0xFF222222) : const Color(0xFFEAECEF),
                                  width: 1,
                                ),
                                boxShadow: isDark
                                    ? null
                                    : [
                                        BoxShadow(
                                          color: const Color(0xFF0F172A).withValues(alpha: 0.04),
                                          blurRadius: 10,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: EdgeInsets.only(bottom: 8.h),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.schedule_rounded,
                                          size: 15.r,
                                          color: GiftPoseColors.primaryColor,
                                        ),
                                        SizedBox(width: 6.w),
                                        Expanded(
                                          child: Text(
                                            section.title,
                                            style: TextStyle(
                                              fontFamily: 'Urbanist',
                                              fontSize: 13.5.sp,
                                              fontWeight: FontWeight.w600,
                                              color: primaryTextColor,
                                            ),
                                          ),
                                        ),
                                        Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 8.w,
                                            vertical: 3.h,
                                          ),
                                          decoration: BoxDecoration(
                                            color: GiftPoseColors.primaryColor.withValues(alpha: 0.1),
                                            borderRadius: BorderRadius.circular(10.r),
                                          ),
                                          child: Text(
                                            "${section.items.length} ${section.items.length == 1 ? 'gift' : 'gifts'}",
                                            style: TextStyle(
                                              fontFamily: 'Urbanist',
                                              fontSize: 11.sp,
                                              fontWeight: FontWeight.w700,
                                              color: GiftPoseColors.primaryColor,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ...List.generate(section.items.length, (iIndex) {
                                  final item = section.items[iIndex];
                                  return InkWell(
                                    onTap: () {
                                      HapticFeedback.lightImpact();
                                      vm.markNotificationRead(item.id);
                                      if (item.data.itemId.isNotEmpty) {
                                        vm
                                            .fetchItemsById(id: item.data.itemId)
                                            .whenComplete(() {
                                          if (vm.fetchItemsByIdMeResponse.data
                                                      ?.success ==
                                                  true &&
                                              context.mounted) {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    DetailsPage(location: location),
                                              ),
                                            );
                                          }
                                        });
                                      }
                                    },
                                    child: Column(
                                      children: [
                                        Padding(
                                          padding: EdgeInsets.symmetric(
                                              vertical: 10.h),
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(8.r),
                                                child: CachedNetworkImage(
                                                  imageUrl: item.img ?? '',
                                                  height: 56.h,
                                                  width: 72.w,
                                                  fit: BoxFit.cover,
                                                  placeholder: (context, url) =>
                                                      Container(
                                                    color: isDark
                                                        ? const Color(0xFF1E1E1E)
                                                        : Colors.grey.shade100,
                                                    child: const Center(
                                                      child:
                                                          CupertinoActivityIndicator(),
                                                    ),
                                                  ),
                                                  errorWidget: (context, url,
                                                          error) =>
                                                      Container(
                                                    color: isDark
                                                        ? const Color(0xFF1E1E1E)
                                                        : Colors.grey.shade200,
                                                    child: Icon(
                                                      Icons.card_giftcard_outlined,
                                                      size: 20.r,
                                                      color:
                                                          Colors.grey.shade400,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              SizedBox(width: 14.w),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Row(
                                                      children: [
                                                        Expanded(
                                                          child: Text(
                                                            item.title,
                                                            style: TextStyle(
                                                              fontFamily: 'Urbanist',
                                                              fontSize: 14.sp,
                                                              fontWeight: item.read
                                                                  ? FontWeight.w500
                                                                  : FontWeight.w600,
                                                              color: primaryTextColor,
                                                            ),
                                                            maxLines: 1,
                                                            overflow:
                                                                TextOverflow.ellipsis,
                                                          ),
                                                        ),
                                                        if (!item.read)
                                                          Container(
                                                            width: 8.r,
                                                            height: 8.r,
                                                            margin: EdgeInsets.only(left: 6.w),
                                                            decoration: const BoxDecoration(
                                                              color: Color(0xFF24B550),
                                                              shape: BoxShape.circle,
                                                            ),
                                                          ),
                                                      ],
                                                    ),
                                                    SizedBox(height: 4.h),
                                                    Text(
                                                      item.message,
                                                      style: TextStyle(
                                                        fontFamily: 'Urbanist',
                                                        fontSize: 12.sp,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                        color:
                                                            secondaryTextColor,
                                                        height: 1.3,
                                                      ),
                                                      maxLines: 2,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Divider(
                                          height: 1,
                                          thickness: 0.8,
                                          color: borderColor,
                                        ),
                                      ],
                                    ),
                                  );
                                }),
                              ],
                            ),
                          );
                        },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}