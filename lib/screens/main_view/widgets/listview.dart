import 'package:cached_network_image/cached_network_image.dart';
import 'package:giftpose/utils/localization_provider.dart';
import 'package:giftpose/utils/network_data_response.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:giftpose/gen/assets.gen.dart';
import 'package:giftpose/screens/main_view/viewmodels/dashboard_viewmodel.dart';
import 'package:giftpose/screens/main_view/views/details_page.dart';
import 'package:giftpose/screens/onboarding/models/fetch_itemsnearme_response.dart';
import 'package:giftpose/utils/router/app_routes.dart';
import 'package:giftpose/utils/theme/giftpose_colors.dart';
import 'package:giftpose/utils/theme/giftpose_text_style.dart';
import 'package:giftpose/utils/theme/theme.dart';
import 'package:giftpose/utils/widgets/premiumcard_list.dart';
import 'package:giftpose/utils/widgets/spacing.dart';
import 'package:provider/provider.dart';

class PremiumUpgradeCard extends StatelessWidget {
  final VoidCallback? onTap;

  const PremiumUpgradeCard({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.r),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFE5CC), Color(0xFFF5D3E9), Color(0xFFD6C7FF)],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 54.w,
              height: 54.h,
              decoration: const BoxDecoration(
                color: Color(0xFFFFF9F5),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(
                  Icons.diamond_outlined,
                  color: const Color(0xFFC2942E),
                  size: 28.r,
                ),
              ),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "Upgrade To Premium",
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF111625),
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    "Enjoy smarter tracking, insights, and ads free experience.",
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF4A5163),
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 8.w),
            Icon(
              Icons.arrow_forward_ios_rounded,
              color: const Color(0xFF6B7280),
              size: 20.r,
            ),
          ],
        ),
      ),
    );
  }
}

class PremiumProCard extends StatelessWidget {
  final VoidCallback? onTap;

  const PremiumProCard({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        HapticFeedback.mediumImpact();
        if (onTap != null) onTap!();
      },
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFFFEF9E7),
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: const Color(0xFFF1C40F).withOpacity(0.4),
            width: 1.w,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFD98C00).withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: EdgeInsets.all(16.w),
        child: Stack(
          children: [
            Positioned(
              right: -10.w,
              bottom: -25.h,
              child: Icon(
                Icons.star,
                size: 90.r,
                color: const Color(0xFFFFF2CC).withOpacity(0.8),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Premium Pro",
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF7E5109),
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: const Color(0xFF7E5109),
                      size: 16.r,
                    ),
                  ],
                ),
                SizedBox(height: 10.h),
                _buildBullet("Unlimited early access"),
                SizedBox(height: 6.h),
                _buildBullet("Priority notifications"),
                SizedBox(height: 6.h),
                _buildBullet("Dedicated support"),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBullet(String text) {
    return Row(
      children: [
        Container(
          width: 5.w,
          height: 5.h,
          decoration: const BoxDecoration(
            color: Color(0xFFD4AC0D),
            shape: BoxShape.circle,
          ),
        ),
        SizedBox(width: 8.w),
        Text(
          text,
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF9A7D0A),
          ),
        ),
      ],
    );
  }
}

class ListViewWidget extends StatelessWidget {
  final ScrollController? scrollController;
  final UserLocation userLocation;
  final bool hasReachedMax;
  final bool isLoadingMore;
  final List<FetchItemsNearMeData>? items;

  const ListViewWidget({
    super.key,
    this.scrollController,
    required this.hasReachedMax,
    required this.isLoadingMore,
    required this.userLocation,
    this.items,
  });

  @override
  Widget build(BuildContext context) {
    const int firstPromoIndex = 2;
    const int secondPromoIndex = 7;

    return Consumer<DashboardViewmodel>(
      builder: (context, dashVM, child) {
        final feedItems = items ?? dashVM.items;

        if (feedItems.isEmpty) {
          return Center(
            child: Text(
              'No items available'.tr(context),
              style: TextStyle(
                fontFamily: 'Urbanist',
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          );
        }

        final bool isSubscribed = dashVM.isSubscribed;
        final bool isLoading =
            dashVM.fetchItemsNearMeResponse.status == Status.LOADING;
        final bool showPromo1 =
            !isSubscribed && !isLoading && feedItems.length > firstPromoIndex;
        final bool showPromo2 =
            !isSubscribed &&
            !isLoading &&
            feedItems.length > (secondPromoIndex - 1);

        int totalItemCount = feedItems.length;
        if (showPromo1) totalItemCount += 1;
        if (showPromo2) totalItemCount += 1;
        if (!hasReachedMax) totalItemCount += 1;

        return ListView.separated(
          controller: scrollController,
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 90.h),
          itemCount: totalItemCount,
          separatorBuilder: (context, index) => YMargin(12.h),
          itemBuilder: (context, index) {
            // 1. First Promo Card
            if (showPromo1 && index == firstPromoIndex) {
              return _AnimatedListItem(
                index: index,
                child: PremiumProCardListview(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    Navigator.pushNamed(context, AppRoutes.premiumSubscription);
                  },
                ),
              );
            }

            // 2. Second Promo Card (PremiumProCard)
            if (showPromo2 && index == secondPromoIndex) {
              return _AnimatedListItem(
                index: index,
                child: PremiumProCardListview(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    Navigator.pushNamed(context, AppRoutes.premiumSubscription);
                  },
                ),
              );
            }

            // Calculate tracking structural map offset shifts
            int dataIndex = index;
            if (showPromo1 && index > firstPromoIndex) {
              dataIndex--;
            }
            if (showPromo2 && index > secondPromoIndex) {
              dataIndex--;
            }

            // 3. Dynamic Footer Loading Indicator
            if (dataIndex >= feedItems.length) {
              return _buildLoadingIndicator();
            }

            // 4. Standard List Item Card Feed Row
            final data = feedItems[dataIndex];
            return _AnimatedListItem(
              index: index,
              child: _ListTapScaleWrapper(
                onTap: () async {
                  HapticFeedback.lightImpact();
                  await dashVM.fetchItemsById(id: data.id);
                  if (context.mounted &&
                      dashVM.fetchItemsByIdMeResponse.data?.success == true) {
                    Navigator.push(
                      context,
                      PageRouteBuilder(
                        transitionDuration: const Duration(milliseconds: 280),
                        reverseTransitionDuration:
                            const Duration(milliseconds: 240),
                        pageBuilder: (context, animation, secondaryAnimation) =>
                            DetailsPage(location: userLocation.city),
                        transitionsBuilder:
                            (context, animation, secondaryAnimation, child) {
                          final curved = CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeOutCubic,
                          );
                          return FadeTransition(
                            opacity: curved,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(0, 0.03),
                                end: Offset.zero,
                              ).animate(curved),
                              child: child,
                            ),
                          );
                        },
                      ),
                    );
                  }
                },
                child: CategoryListItem(
                  response: data,
                  userLocation: userLocation,
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildLoadingIndicator() {
    if (!isLoadingMore) return const SizedBox.shrink();

    return Container(
      height: 60,
      alignment: Alignment.center,
      child: Center(
        child: CircularProgressIndicator(
          color: GiftPoseColors.primaryColor,
          strokeWidth: 2,
        ),
      ),
    );
  }
}

class _AnimatedListItem extends StatelessWidget {
  final int index;
  final Widget child;

  const _AnimatedListItem({required this.index, required this.child});

  @override
  Widget build(BuildContext context) {
    final delayMs = (index % 6) * 35;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 300 + delayMs),
      curve: Curves.easeOutCubic,
      builder: (context, value, childWidget) {
        return Opacity(
          opacity: value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, 10 * (1 - value)),
            child: childWidget,
          ),
        );
      },
      child: child,
    );
  }
}

class _ListTapScaleWrapper extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;

  const _ListTapScaleWrapper({required this.child, required this.onTap});

  @override
  State<_ListTapScaleWrapper> createState() => _ListTapScaleWrapperState();
}

class _ListTapScaleWrapperState extends State<_ListTapScaleWrapper> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}

class CategoryListItem extends StatelessWidget {
  final FetchItemsNearMeData response;
  final UserLocation userLocation;

  const CategoryListItem({
    super.key,
    required this.response,
    required this.userLocation,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryTextColor = isDark ? Colors.white : const Color(0xFF111827);
    final secondaryTextColor =
        isDark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280);

    return Container(
      padding: EdgeInsets.all(10.r),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF121212) : Colors.white,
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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 112.w,
            height: 82.h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF1F5F9),
                width: 1,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(11.r),
              child: CachedNetworkImage(
                imageUrl: response.thumbnail ?? '',
                fit: BoxFit.cover,
                fadeInDuration: const Duration(milliseconds: 220),
                errorWidget: (context, url, error) => Container(
                  color: isDark
                      ? const Color(0xFF1C1C1C)
                      : Colors.grey.shade100,
                  child: Icon(
                    Icons.image_not_supported_outlined,
                    color: Colors.grey.shade500,
                    size: 22.r,
                  ),
                ),
                placeholder: (context, url) => Container(
                  color: isDark
                      ? const Color(0xFF1C1C1C)
                      : Colors.grey.shade100,
                  child: const Center(child: CupertinoActivityIndicator()),
                ),
              ),
            ),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  response.name,
                  style: TextStyle(
                    fontFamily: 'Urbanist',
                    fontWeight: FontWeight.w600,
                    fontSize: 14.sp,
                    letterSpacing: -0.15,
                    color: primaryTextColor,
                    height: 1.3,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 6.h),
                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 13.5.r,
                      color: secondaryTextColor,
                    ),
                    SizedBox(width: 4.w),
                    Expanded(
                      child: Text(
                        userLocation.city.isNotEmpty
                            ? userLocation.city
                            : "United Kingdom",
                        style: TextStyle(
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w400,
                          fontSize: 12.sp,
                          color: secondaryTextColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          Icon(
            Icons.chevron_right_rounded,
            size: 18.r,
            color: secondaryTextColor.withValues(alpha: 0.6),
          ),
        ],
      ),
    );
  }
}
