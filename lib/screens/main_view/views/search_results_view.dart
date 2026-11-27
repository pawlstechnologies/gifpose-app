import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:giftpose/gen/assets.gen.dart';
import 'package:giftpose/screens/main_view/viewmodels/dashboard_viewmodel.dart';
import 'package:giftpose/screens/main_view/views/details_page.dart';
import 'package:giftpose/screens/onboarding/models/search_response.dart';
import 'package:giftpose/services/network_services/network_response.dart';
import 'package:giftpose/services/search_history_service.dart';
import 'package:giftpose/utils/localization_provider.dart';
import 'package:giftpose/utils/theme/giftpose_colors.dart';
import 'package:giftpose/utils/widgets/Giftpose_basescafold.dart';
import 'package:giftpose/utils/widgets/spacing.dart';
import 'package:provider/provider.dart';

class SearchResultsView extends StatefulWidget {
  final String initialQuery;

  const SearchResultsView({super.key, required this.initialQuery});

  @override
  State<SearchResultsView> createState() => _SearchResultsViewState();
}

class _SearchResultsViewState extends State<SearchResultsView> {
  late final TextEditingController _searchCtrl;
  final FocusNode _focusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController(text: widget.initialQuery);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.initialQuery.trim().isNotEmpty) {
        _performSearch(widget.initialQuery.trim());
      }
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _focusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _performSearch(String query) {
    if (query.trim().isEmpty) return;
    final trimmed = query.trim();
    SearchHistoryService.instance.addQuery(trimmed);
    final vm = context.read<DashboardViewmodel>();
    vm.search(context: context, keywords: [trimmed]);
  }

  @override
  Widget build(BuildContext context) {
    return GiftPoseBaseScaffold(
      showAppBar: false,
      includeHorizontalPadding: false,
      includeVerticalPadding: false,
      hasGradient: false,
      builder: (size) {
        return Consumer<DashboardViewmodel>(
          builder: (context, vm, child) {
            final isLoading = isApiResponseLoading(vm.globalSearchResponse);
            final items = vm.itemsSearch;

            return SafeArea(
              child: Column(
                children: [
                  YMargin(12.h),

                  // Header with Back button and Title
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: InkWell(
                            onTap: () {
                              HapticFeedback.heavyImpact();
                              Navigator.pop(context);
                            },
                            child: Padding(
                              padding: EdgeInsets.all(8.r),
                              child: Assets.icons.back.svg(
                                color: Theme.of(context).textTheme.bodyLarge?.color,
                                width: 20.w,
                                height: 20.w,
                              ),
                            ),
                          ),
                        ),
                        Text(
                          "Search Results".tr(context),
                          style: TextStyle(
                            fontFamily: 'Urbanist',
                            fontSize: 17.sp,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.2,
                            color: Theme.of(context).textTheme.bodyLarge?.color,
                          ),
                        ),
                      ],
                    ),
                  ),

                  YMargin(16.h),

                  // Search Bar
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Container(
                      height: 46.h,
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? const Color(0xFF141414)
                            : const Color(0xFFF9FAFB),
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? const Color(0xFF2A2A2A)
                              : const Color(0xFFE5E7EB),
                        ),
                      ),
                      child: Row(
                        children: [
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 14.w),
                            child: Assets.icons.search.svg(
                              color: GiftPoseColors.primaryColor,
                              width: 18.w,
                            ),
                          ),
                          Expanded(
                            child: TextField(
                              controller: _searchCtrl,
                              focusNode: _focusNode,
                              style: TextStyle(
                                fontFamily: 'Urbanist',
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w500,
                                color: Theme.of(context).textTheme.bodyLarge?.color,
                              ),
                              decoration: InputDecoration(
                                hintText: "Search for items".tr(context),
                                hintStyle: TextStyle(
                                  fontFamily: 'Urbanist',
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w400,
                                  color: Colors.grey.shade500,
                                ),
                                border: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.symmetric(vertical: 12.h),
                              ),
                              onChanged: (val) {
                                setState(() {});
                              },
                              onSubmitted: (val) {
                                _performSearch(val);
                              },
                            ),
                          ),
                          if (_searchCtrl.text.isNotEmpty)
                            IconButton(
                              icon: Icon(Icons.cancel_rounded, size: 18.r, color: Colors.grey),
                              onPressed: () {
                                _searchCtrl.clear();
                                setState(() {});
                              },
                            ),
                        ],
                      ),
                    ),
                  ),

                  YMargin(16.h),

                  // Content
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: isLoading
                          ? Center(
                              key: const ValueKey('loading'),
                              child: CircularProgressIndicator(
                                color: GiftPoseColors.primaryColor,
                              ),
                            )
                          : items.isEmpty
                              ? _buildEmptyState(context)
                              : _buildResultsGrid(context, vm, items),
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

  Widget _buildResultsGrid(
    BuildContext context,
    DashboardViewmodel vm,
    List<SearchData> items,
  ) {
    return GridView.builder(
      key: const ValueKey('results_grid'),
      controller: _scrollController,
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.74,
        crossAxisSpacing: 14.w,
        mainAxisSpacing: 18.h,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return _buildItemCard(context, vm, item);
      },
    );
  }

  Widget _buildItemCard(
    BuildContext context,
    DashboardViewmodel vm,
    SearchData item,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryTextColor = isDark ? Colors.white : const Color(0xFF111827);
    final secondaryTextColor =
        isDark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280);

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        vm.fetchItemsById(id: item.id).whenComplete(() {
          if (vm.fetchItemsByIdMeResponse.data?.success == true && context.mounted) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DetailsPage(
                  location: vm.fetchItemsNearMeResponse.data?.userLocation.city ?? "United Kingdom",
                ),
              ),
            );
          }
        });
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(
                  color: isDark ? const Color(0xFF222222) : const Color(0xFFF3F4F6),
                  width: 1,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(13.r),
                child: CachedNetworkImage(
                  imageUrl: item.thumbnail,
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
                  fadeInDuration: const Duration(milliseconds: 220),
                  placeholder: (context, url) => Container(
                    color: isDark ? const Color(0xFF181818) : Colors.grey.shade100,
                    child: const Center(child: CupertinoActivityIndicator()),
                  ),
                  errorWidget: (context, url, err) => Container(
                    color: isDark ? const Color(0xFF181818) : Colors.grey.shade100,
                    child: Icon(Icons.image_not_supported_outlined, color: Colors.grey.shade500),
                  ),
                ),
              ),
            ),
          ),

          YMargin(8.h),

          // Title
          Text(
            item.name.isNotEmpty ? item.name : "Gift Item",
            style: TextStyle(
              fontFamily: 'Urbanist',
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.15,
              color: primaryTextColor,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),

          YMargin(3.h),

          // Location
          Row(
            children: [
              Icon(
                Icons.location_on_outlined,
                size: 13.5.r,
                color: secondaryTextColor,
              ),
              XMargin(3.w),
              Expanded(
                child: Text(
                  item.distanceInMiles > 0
                      ? "${item.distanceInMiles.toStringAsFixed(1)} miles away"
                      : "United Kingdom",
                  style: TextStyle(
                    fontFamily: 'Urbanist',
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w400,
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
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final strokeColor = isDark ? Colors.white70 : const Color(0xFF222222);

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 40.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Cracked Magnifying Glass Custom Painter
            CustomPaint(
              size: Size(110.w, 110.w),
              painter: _CrackedMagnifierPainter(color: strokeColor),
            ),

            YMargin(28.h),

            Text(
              "No Results Found".tr(context),
              style: TextStyle(
                fontFamily: 'Urbanist',
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
            ),

            YMargin(8.h),

            Text(
              "We couldnt find what you are looking for.\nTry a different keyword".tr(context),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Urbanist',
                fontSize: 13.sp,
                fontWeight: FontWeight.w400,
                height: 1.4,
                color: Colors.grey.shade600,
              ),
            ),

            YMargin(40.h),
          ],
        ),
      ),
    );
  }
}

/// Custom painter for cracked magnifying glass empty state
class _CrackedMagnifierPainter extends CustomPainter {
  final Color color;

  _CrackedMagnifierPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final cx = size.width * 0.42;
    final cy = size.height * 0.40;
    final r = size.width * 0.30;

    // 1. Lens Circle
    canvas.drawCircle(Offset(cx, cy), r, strokePaint);

    // 2. Handle
    final handleStart = Offset(cx + r * 0.70, cy + r * 0.70);
    final handleEnd = Offset(size.width * 0.88, size.height * 0.88);

    // Draw handle with rounded pill outline
    const handleWidth = 7.0;

    final dx = handleWidth * 0.707;
    final dy = -handleWidth * 0.707;

    final handlePath = Path()
      ..moveTo(handleStart.dx + dx, handleStart.dy + dy)
      ..lineTo(handleEnd.dx + dx, handleEnd.dy + dy)
      ..arcToPoint(
        Offset(handleEnd.dx - dx, handleEnd.dy - dy),
        radius: const Radius.circular(8),
      )
      ..lineTo(handleStart.dx - dx, handleStart.dy - dy)
      ..close();

    canvas.drawPath(handlePath, strokePaint);

    // 3. Crack lines inside lens
    final crackPath = Path()
      // Top jagged crack
      ..moveTo(cx - r * 0.45, cy - r * 0.85)
      ..lineTo(cx - r * 0.15, cy - r * 0.40)
      ..lineTo(cx + r * 0.05, cy - r * 0.10)
      ..lineTo(cx + r * 0.50, cy - r * 0.35)
      ..lineTo(cx + r * 0.85, cy - r * 0.45)
      // Branch to center
      ..moveTo(cx + r * 0.05, cy - r * 0.10)
      ..lineTo(cx - r * 0.10, cy + r * 0.20)
      ..lineTo(cx - r * 0.40, cy + r * 0.25)
      ..lineTo(cx - r * 0.75, cy + r * 0.45)
      // Cross shatter
      ..moveTo(cx + r * 0.05, cy - r * 0.10)
      ..lineTo(cx + r * 0.25, cy + r * 0.25)
      ..lineTo(cx + r * 0.40, cy + r * 0.20)
      ..lineTo(cx + r * 0.70, cy + r * 0.45);

    canvas.drawPath(crackPath, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _CrackedMagnifierPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
