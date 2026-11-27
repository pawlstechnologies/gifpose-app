// screens/main_view/widgets/gridview.dart
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:giftpose/utils/network_data_response.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:giftpose/gen/assets.gen.dart';
import 'package:giftpose/screens/main_view/viewmodels/dashboard_viewmodel.dart';
import 'package:giftpose/screens/main_view/views/details_page.dart';
import 'package:giftpose/screens/onboarding/models/fetch_itemsnearme_response.dart';
import 'package:giftpose/utils/router/app_routes.dart';
import 'package:giftpose/utils/theme/giftpose_colors.dart';
import 'package:giftpose/utils/theme/giftpose_text_style.dart';
import 'package:giftpose/utils/theme/theme.dart';
import 'package:giftpose/utils/widgets/premiumcardtwo.dart';
import 'package:giftpose/utils/widgets/spacing.dart';
import 'package:provider/provider.dart';

// PremiumUpgradeCard configured as a Grid Item matching the image dimensions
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
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.r),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFE5CC), Color(0xFFF5D3E9), Color(0xFFD6C7FF)],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        padding: EdgeInsets.all(12.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 44.w,
              height: 44.h,
              decoration: const BoxDecoration(
                color: Color(0xFFFFF9F5),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(
                  Icons.diamond_outlined,
                  color: const Color(0xFFC2942E),
                  size: 22.r,
                ),
              ),
            ),
            YMargin(12.h),
            Text(
              "Go Premium",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF111625),
              ),
            ),
            YMargin(4.h),
            Expanded(
              child: Text(
                "Enjoy smarter tracking & ad-free browsing.",
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF4A5163),
                  height: 1.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CategoryGrid extends StatelessWidget {
  final List<FetchItemsNearMeData> items;
  final UserLocation userLocation;
  final int crossAxisCount;
  final double childAspectRatio;
  final double spacing;
  final ScrollController? scrollController;
  final bool hasReachedMax;
  final bool isLoadingMore;

  CategoryGrid({
    super.key,
    required this.items,
    required this.userLocation,
    this.crossAxisCount = 2,
    this.childAspectRatio = 0.48,
    this.spacing = 6,
    this.scrollController,
    required this.hasReachedMax,
    required this.isLoadingMore,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<DashboardViewmodel>(
      builder: (context, vm, child) {
        final int seedModifier = items.length;

        // Slot position 1: Renders early in the scroll cycle (anywhere between grid slot index 2 to 4)
        final int premiumPromoIndex1 = 8 + (seedModifier % 3);

        // Slot position 2: Forced to stay at least 8 elements lower down the scroll path
        // (anywhere between grid slot index 10 to 13) preventing them from cluttering together.
        final int premiumPromoIndex2 =
            premiumPromoIndex1 + 19 + (seedModifier % 4);

        final bool isSubscribed = vm.isSubscribed;
        final bool isLoading =
            vm.fetchItemsNearMeResponse.status == Status.LOADING;
        // Evaluate flags checking if data array length qualifies to display the ad cards safely
        final bool displayPromo1 =
            !isSubscribed && !isLoading && items.length > premiumPromoIndex1;
        final bool displayPromo2 =
            !isSubscribed &&
            !isLoading &&
            items.length > (premiumPromoIndex2 - 1);

        // Calculate layout totals including offsets
        int totalGridItems = items.length;
        if (displayPromo1) totalGridItems += 1;
        if (displayPromo2) totalGridItems += 1;

        return CustomScrollView(
          controller: scrollController,
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            SliverPadding(padding: EdgeInsets.only(top: 12.h)),

            // Reunified Single Grid handling dynamic structural inline transformations
            SliverPadding(
              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 90.h),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  childAspectRatio: childAspectRatio,
                  crossAxisSpacing: spacing,
                  mainAxisSpacing: spacing + 6.h,
                ),
                delegate: SliverChildBuilderDelegate((context, index) {
                  // Render First Premium Promo Card Position
                  if (displayPromo1 && index == premiumPromoIndex1) {
                    return _AnimatedFeedItem(
                      index: index,
                      child: PremiumProCardGridview(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          Navigator.pushNamed(
                            context,
                            AppRoutes.premiumSubscription,
                          );
                        },
                      ),
                    );
                  }

                  // Render Second Premium Promo Card Position
                  if (displayPromo2 && index == premiumPromoIndex2) {
                    return _AnimatedFeedItem(
                      index: index,
                      child: PremiumProCardGridview(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          Navigator.pushNamed(
                            context,
                            AppRoutes.premiumSubscription,
                          );
                        },
                      ),
                    );
                  }

                  // Shift data reading indices based on current map rendering states
                  int adjustedDataIndex = index;
                  if (displayPromo1 && index > premiumPromoIndex1) {
                    adjustedDataIndex--;
                  }
                  if (displayPromo2 && index > premiumPromoIndex2) {
                    adjustedDataIndex--;
                  }

                  // Fallback defensive safety check
                  if (adjustedDataIndex >= items.length ||
                      adjustedDataIndex < 0) {
                    return const SizedBox.shrink();
                  }

                  final data = items[adjustedDataIndex];
                  return _AnimatedFeedItem(
                    index: index,
                    child: _buildGridItem(context, vm, data),
                  );
                }, childCount: totalGridItems),
              ),
            ),

            // Dynamic Pagination Indicator Footer
            if (!hasReachedMax)
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.only(bottom: 20.h, top: 15.h),
                  child: _buildLoadingIndicator(),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildGridItem(
    BuildContext context,
    DashboardViewmodel vm,
    FetchItemsNearMeData data,
  ) {
    return _ScaleTapWrapper(
      onTap: () async {
        HapticFeedback.lightImpact();
        await vm.fetchItemsById(id: data.id);
        if (context.mounted &&
            vm.fetchItemsByIdMeResponse.data?.success == true) {
          Navigator.push(
            context,
            PageRouteBuilder(
              transitionDuration: const Duration(milliseconds: 280),
              reverseTransitionDuration: const Duration(milliseconds: 240),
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
      child: CategoryGridItem(response: data, userLocation: userLocation),
    );
  }

  Widget _buildLoadingIndicator() {
    if (!isLoadingMore) return const SizedBox.shrink();
    return Container(
      height: 80,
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

class _AnimatedFeedItem extends StatelessWidget {
  final int index;
  final Widget child;

  const _AnimatedFeedItem({required this.index, required this.child});

  @override
  Widget build(BuildContext context) {
    final delayMs = (index % 8) * 35;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 320 + delayMs),
      curve: Curves.easeOutCubic,
      builder: (context, value, childWidget) {
        return Opacity(
          opacity: value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, 12 * (1 - value)),
            child: childWidget,
          ),
        );
      },
      child: child,
    );
  }
}

class _ScaleTapWrapper extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;

  const _ScaleTapWrapper({required this.child, required this.onTap});

  @override
  State<_ScaleTapWrapper> createState() => _ScaleTapWrapperState();
}

class _ScaleTapWrapperState extends State<_ScaleTapWrapper> {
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
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 130),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}

class CategoryGridItem extends StatelessWidget {
  final FetchItemsNearMeData response;
  final UserLocation userLocation;
  const CategoryGridItem({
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
      padding: EdgeInsets.all(8.r),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: CachedNetworkImage(
                imageUrl: response.thumbnail ?? '',
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
                fadeInDuration: const Duration(milliseconds: 220),
                errorWidget: (context, url, error) => Container(
                  width: double.infinity,
                  height: double.infinity,
                  color:
                      isDark ? const Color(0xFF181818) : Colors.grey.shade100,
                  child: Icon(
                    Icons.image_not_supported_outlined,
                    color: Colors.grey.shade500,
                    size: 24.r,
                  ),
                ),
                placeholder: (context, url) => Container(
                  width: double.infinity,
                  height: double.infinity,
                  color:
                      isDark ? const Color(0xFF181818) : Colors.grey.shade100,
                  child: const Center(child: CupertinoActivityIndicator()),
                ),
              ),
            ),
          ),
          YMargin(8.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 2.w),
            child: Text(
              response.name,
              style: TextStyle(
                fontFamily: 'Urbanist',
                fontWeight: FontWeight.w600,
                fontSize: 13.5.sp,
                letterSpacing: -0.15,
                color: primaryTextColor,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          YMargin(3.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 2.w),
            child: Row(
              children: [
                Icon(
                  Icons.location_on_outlined,
                  size: 13.r,
                  color: secondaryTextColor,
                ),
                XMargin(3.w),
                Expanded(
                  child: Text(
                    userLocation.city.isNotEmpty
                        ? userLocation.city
                        : "United Kingdom",
                    style: TextStyle(
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w400,
                      fontSize: 11.5.sp,
                      color: secondaryTextColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          YMargin(2.h),
        ],
      ),
    );
  }
}
