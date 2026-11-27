import 'dart:async';
import 'dart:ui';
import 'package:adaptive_theme/adaptive_theme.dart';
import 'package:flutter/material.dart';
import 'package:giftpose/screens/main_view/views/search_results_view.dart';
import 'package:giftpose/services/notification_services/notification_navigation_handler.dart';
import 'package:giftpose/services/search_history_service.dart';
import 'package:giftpose/screens/onboarding/models/fetch_itemsnearme_response.dart';
import 'package:giftpose/utils/localization_provider.dart';
import 'package:giftpose/utils/string_util_method.dart';

import 'package:giftpose/gen/assets.gen.dart';
import 'package:giftpose/screens/main_view/widgets/gridview.dart';
import 'package:giftpose/screens/main_view/widgets/listview.dart';
import 'package:giftpose/screens/onboarding/views/postcode_view.dart';
import 'package:giftpose/screens/requester_flow/views/post_an_item.dart';
import 'package:giftpose/screens/requester_flow/viewmodels/requester_viewmodel.dart';
import 'package:giftpose/services/network_services/network_response.dart';
import 'package:giftpose/utils/router/utils.dart';
import 'package:giftpose/utils/theme/giftpose_colors.dart';
import 'package:giftpose/utils/theme/theme.dart';
import 'package:giftpose/utils/widgets/Giftpose_basescafold.dart';
import 'package:giftpose/utils/widgets/logo_loading_overlay.dart';
import 'package:giftpose/utils/widgets/spacing.dart';
import 'package:giftpose/utils/widgets/giftpose_button.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../viewmodels/dashboard_viewmodel.dart';

class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView>
    with SingleTickerProviderStateMixin {
  final searchCtrl = TextEditingController();
  bool isList = false;
  bool _postBtnPressed = false;
  bool _bannerPressed = false;
  final ScrollController _scrollController = ScrollController();
  OverlayEntry? _overlayEntry;
  final FocusNode _searchFocus = FocusNode();
  late final AnimationController _overlayAnimController;
  late final Animation<double> _overlayFadeAnim;
  late final Animation<Offset> _overlaySlideAnim;

  List<String> _searchHistory = [];
  String? _itemSelectedForDelete;
  bool _hasSeenLongPressTooltip = true;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _overlayAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
      reverseDuration: const Duration(milliseconds: 210),
    );
    _overlayFadeAnim = CurvedAnimation(
      parent: _overlayAnimController,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    _overlaySlideAnim = Tween<Offset>(
      begin: const Offset(0, -0.06),
      end: Offset.zero,
    ).animate(_overlayFadeAnim);

    searchCtrl.addListener(() {
      if (mounted) {
        setState(() {});
        _overlayEntry?.markNeedsBuild();
      }
    });

    _loadHistory();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      try {
        final brightness = MediaQuery.platformBrightnessOf(context);
        final currentAdaptive = AdaptiveTheme.of(context);
        if (brightness == Brightness.dark &&
            currentAdaptive.mode != AdaptiveThemeMode.dark) {
          currentAdaptive.setDark();
        } else if (brightness == Brightness.light &&
            currentAdaptive.mode != AdaptiveThemeMode.light) {
          currentAdaptive.setLight();
        }
      } catch (_) {}
      final vm = context.read<DashboardViewmodel>();
      Future.microtask(() => vm.fetchItemsNearMe());
      Future.microtask(() => vm.getDeviceId());
      Future.microtask(() => vm.getFcmToken());
      Future.microtask(() {
        if (mounted) vm.checkUserSession(context);
      });
      Future.microtask(() => vm.fetchAlertList());
      Future.microtask(() => vm.fetchNotification());
      Future.microtask(() => vm.fetchCurrentSubscription());
      Future.microtask(() => vm.fetchSubscriptionList());
      Future.microtask(() {
        if (mounted) {
          NotificationNavigationHandler.checkPendingNotification(context);
        }
      });
    });
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        _scrollController.addListener(_onScroll);
      }
    });
  }

  Future<void> _loadHistory() async {
    final history = await SearchHistoryService.instance.getHistory();
    final tooltipSeen =
        await SearchHistoryService.instance.hasSeenLongPressTooltip();
    if (mounted) {
      setState(() {
        _searchHistory = history;
        _hasSeenLongPressTooltip = tooltipSeen;
      });
      _overlayEntry?.markNeedsBuild();
    }
  }

  Future<void> _submitSearch(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;
    await SearchHistoryService.instance.addQuery(trimmed);
    await _loadHistory();
    searchCtrl.text = trimmed;
    await _closeSearchOverlay();
    if (!mounted) return;
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 280),
        reverseTransitionDuration: const Duration(milliseconds: 240),
        pageBuilder: (context, animation, secondaryAnimation) =>
            SearchResultsView(initialQuery: trimmed),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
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

  /// IMMEDIATELY REMOVE OVERLAY (used in dispose)
  void removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    _itemSelectedForDelete = null;
  }

  /// SMOOTHLY CLOSE COVERED SEARCH OVERLAY
  Future<void> _closeSearchOverlay() async {
    if (_overlayEntry == null) return;
    _searchFocus.unfocus();
    try {
      await _overlayAnimController.reverse();
    } catch (_) {}
    removeOverlay();
  }

  /// OPEN COVERED SEARCH OVERLAY
  void _openSearchOverlay(DashboardViewmodel vm) {
    removeOverlay();
    _overlayEntry = _createCoveredSearchOverlay(vm);
    Overlay.of(context).insert(_overlayEntry!);
    _overlayAnimController.forward(from: 0.0);
    Future.delayed(const Duration(milliseconds: 80), () {
      if (mounted && _overlayEntry != null) {
        _searchFocus.requestFocus();
      }
    });
  }

  /// CREATE COVERED SEARCH OVERLAY
  OverlayEntry _createCoveredSearchOverlay(DashboardViewmodel vm) {
    return OverlayEntry(
      builder: (overlayContext) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final surfaceColor = isDark ? const Color(0xFF141414) : Colors.white;
        final inputBgColor =
            isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF9FAFB);
        final borderColor =
            isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE5E7EB);
        final primaryTextColor =
            isDark ? Colors.white : const Color(0xFF111827);
        final secondaryTextColor =
            isDark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280);

        return Material(
          color: Colors.transparent,
          child: Stack(
            children: [
              // Covered blurred + dimmed backdrop
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _closeSearchOverlay,
                  child: FadeTransition(
                    opacity: _overlayFadeAnim,
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                      child: Container(
                        color: Colors.black.withValues(
                          alpha: isDark ? 0.68 : 0.45,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Top covered search panel
              SafeArea(
                bottom: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
                  child: SlideTransition(
                    position: _overlaySlideAnim,
                    child: FadeTransition(
                      opacity: _overlayFadeAnim,
                      child: StatefulBuilder(
                        builder: (context, setOverlayState) {
                          final text = searchCtrl.text.trim();
                          final rawData = vm.searchPredictionResponse.data;
                          final predictions = <String>{
                            if (rawData != null) ...[
                              ...rawData.data.contents.map((c) => c.name),
                              ...rawData.data.subcategories.map((s) => s.name),
                              ...rawData.contents,
                            ]
                          }.where((s) => s.trim().isNotEmpty).toList();

                          return Container(
                            decoration: BoxDecoration(
                              color: surfaceColor,
                              borderRadius: BorderRadius.circular(20.r),
                              border: Border.all(
                                color: borderColor,
                                width: 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.22),
                                  blurRadius: 24,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            padding: EdgeInsets.fromLTRB(
                              16.w,
                              16.h,
                              16.w,
                              18.h,
                            ),
                            child: AnimatedSize(
                              duration: const Duration(milliseconds: 220),
                              curve: Curves.easeOutCubic,
                              alignment: Alignment.topCenter,
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxHeight:
                                      MediaQuery.of(context).size.height * 0.56,
                                ),
                                child: SingleChildScrollView(
                                  physics: const BouncingScrollPhysics(),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      // Search Input Bar Row
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Container(
                                              height: 46.h,
                                              decoration: BoxDecoration(
                                                color: inputBgColor,
                                                borderRadius:
                                                    BorderRadius.circular(12.r),
                                                border: Border.all(
                                                  color: GiftPoseColors
                                                      .primaryColor,
                                                  width: 1.2,
                                                ),
                                              ),
                                              child: Row(
                                                children: [
                                                  Padding(
                                                    padding: EdgeInsets.only(
                                                      left: 14.w,
                                                      right: 10.w,
                                                    ),
                                                    child: Assets.icons.search
                                                        .svg(
                                                          color: GiftPoseColors
                                                              .primaryColor,
                                                          width: 17.r,
                                                          height: 17.r,
                                                        ),
                                                  ),
                                                  Expanded(
                                                    child: TextField(
                                                      controller: searchCtrl,
                                                      focusNode: _searchFocus,
                                                      textInputAction:
                                                          TextInputAction
                                                              .search,
                                                      style: TextStyle(
                                                        fontFamily: 'Urbanist',
                                                        fontSize: 14.sp,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                        color: primaryTextColor,
                                                      ),
                                                      decoration:
                                                          InputDecoration(
                                                            hintText:
                                                                "Search for items..."
                                                                    .tr(
                                                                      context,
                                                                    ),
                                                            hintStyle: TextStyle(
                                                              fontFamily:
                                                                  'Urbanist',
                                                              fontSize: 14.sp,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w400,
                                                              color:
                                                                  secondaryTextColor,
                                                            ),
                                                            border: InputBorder
                                                                .none,
                                                            isDense: true,
                                                            contentPadding:
                                                                EdgeInsets.symmetric(
                                                                  vertical:
                                                                      11.h,
                                                                ),
                                                          ),
                                                      onChanged: (value) {
                                                        setOverlayState(() {});
                                                        _debounceTimer
                                                            ?.cancel();
                                                        _debounceTimer = Timer(
                                                          const Duration(
                                                            milliseconds: 280,
                                                          ),
                                                          () async {
                                                            if (value
                                                                .trim()
                                                                .isNotEmpty) {
                                                              await vm.searchPrediction(
                                                                context:
                                                                    context,
                                                                keywords: [
                                                                  value.trim(),
                                                                ],
                                                              );
                                                            }
                                                            if (_overlayEntry !=
                                                                null) {
                                                              setOverlayState(
                                                                () {},
                                                              );
                                                            }
                                                          },
                                                        );
                                                      },
                                                      onSubmitted: (value) {
                                                        _submitSearch(value);
                                                      },
                                                    ),
                                                  ),
                                                  if (searchCtrl
                                                      .text
                                                      .isNotEmpty)
                                                    GestureDetector(
                                                      onTap: () {
                                                        searchCtrl.clear();
                                                        setOverlayState(() {});
                                                      },
                                                      child: Padding(
                                                        padding:
                                                            EdgeInsets.symmetric(
                                                              horizontal: 10.w,
                                                            ),
                                                        child: Icon(
                                                          Icons.cancel_rounded,
                                                          size: 18.r,
                                                          color:
                                                              secondaryTextColor,
                                                        ),
                                                      ),
                                                    ),
                                                ],
                                              ),
                                            ),
                                          ),
                                          SizedBox(width: 12.w),
                                          GestureDetector(
                                            onTap: () {
                                              HapticFeedback.selectionClick();
                                              _closeSearchOverlay();
                                            },
                                            child: Padding(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 4.w,
                                                vertical: 8.h,
                                              ),
                                              child: Text(
                                                "Cancel".tr(context),
                                                style: TextStyle(
                                                  fontFamily: 'Urbanist',
                                                  fontSize: 13.5.sp,
                                                  fontWeight: FontWeight.w500,
                                                  color: secondaryTextColor,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),

                                      YMargin(16.h),

                                      // Autocomplete suggestions if text is entered
                                      if (text.isNotEmpty) ...[
                                        if (predictions.isNotEmpty) ...[
                                          ...predictions.take(5).map((pred) {
                                            return InkWell(
                                              borderRadius:
                                                  BorderRadius.circular(10.r),
                                              onTap: () => _submitSearch(pred),
                                              child: Padding(
                                                padding: EdgeInsets.symmetric(
                                                  vertical: 9.h,
                                                  horizontal: 4.w,
                                                ),
                                                child: Row(
                                                  children: [
                                                    Icon(
                                                      Icons.search_rounded,
                                                      size: 16.r,
                                                      color: secondaryTextColor,
                                                    ),
                                                    SizedBox(width: 10.w),
                                                    Expanded(
                                                      child:
                                                          _buildHighlightedText(
                                                            pred,
                                                            text,
                                                            isDark,
                                                          ),
                                                    ),
                                                    Icon(
                                                      Icons.north_west_rounded,
                                                      size: 14.r,
                                                      color: secondaryTextColor
                                                          .withValues(
                                                            alpha: 0.6,
                                                          ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            );
                                          }),
                                          YMargin(4.h),
                                        ],
                                        // Search for "<text>" row
                                        InkWell(
                                          borderRadius: BorderRadius.circular(
                                            10.r,
                                          ),
                                          onTap: () => _submitSearch(text),
                                          child: Padding(
                                            padding: EdgeInsets.symmetric(
                                              vertical: 8.h,
                                              horizontal: 4.w,
                                            ),
                                            child: Row(
                                              children: [
                                                Container(
                                                  width: 26.r,
                                                  height: 26.r,
                                                  decoration: BoxDecoration(
                                                    color: GiftPoseColors
                                                        .primaryColor
                                                        .withValues(
                                                          alpha: 0.14,
                                                        ),
                                                    shape: BoxShape.circle,
                                                  ),
                                                  child: Icon(
                                                    Icons
                                                        .arrow_forward_rounded,
                                                    size: 14.r,
                                                    color: GiftPoseColors
                                                        .primaryColor,
                                                  ),
                                                ),
                                                SizedBox(width: 10.w),
                                                Expanded(
                                                  child: RichText(
                                                    text: TextSpan(
                                                      text: "Search for ",
                                                      style: TextStyle(
                                                        fontFamily: 'Urbanist',
                                                        fontSize: 13.5.sp,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                        color:
                                                            secondaryTextColor,
                                                      ),
                                                      children: [
                                                        TextSpan(
                                                          text: '"$text"',
                                                          style: TextStyle(
                                                            fontFamily:
                                                                'Urbanist',
                                                            fontSize: 13.5.sp,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                            color:
                                                                primaryTextColor,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        YMargin(12.h),
                                        Divider(
                                          color: borderColor,
                                          height: 1,
                                        ),
                                        YMargin(12.h),
                                      ],

                                      // History section header
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            text.isEmpty
                                                ? "Search History".tr(context)
                                                : "Most Recent Search".tr(
                                                    context,
                                                  ),
                                            style: TextStyle(
                                              fontFamily: 'Urbanist',
                                              fontSize: 13.sp,
                                              fontWeight: FontWeight.w600,
                                              letterSpacing: -0.1,
                                              color: primaryTextColor,
                                            ),
                                          ),
                                          if (_searchHistory.isNotEmpty)
                                            GestureDetector(
                                              onTap: () async {
                                                await SearchHistoryService
                                                    .instance
                                                    .clearHistory();
                                                _searchHistory = [];
                                                _itemSelectedForDelete = null;
                                                setOverlayState(() {});
                                                setState(() {});
                                              },
                                              child: Text(
                                                "Clear".tr(context),
                                                style: TextStyle(
                                                  fontFamily: 'Urbanist',
                                                  fontSize: 12.5.sp,
                                                  fontWeight: FontWeight.w500,
                                                  color: secondaryTextColor,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),

                                      YMargin(10.h),

                                      // History chips wrap
                                      if (_searchHistory.isEmpty)
                                        Padding(
                                          padding: EdgeInsets.symmetric(
                                            vertical: 6.h,
                                          ),
                                          child: Text(
                                            "No recent searches",
                                            style: TextStyle(
                                              fontFamily: 'Urbanist',
                                              fontSize: 12.5.sp,
                                              fontWeight: FontWeight.w400,
                                              color: secondaryTextColor,
                                            ),
                                          ),
                                        )
                                      else
                                        Wrap(
                                          spacing: 8.w,
                                          runSpacing: 8.h,
                                          children: _searchHistory.map((item) {
                                            final isSelected =
                                                _itemSelectedForDelete == item;
                                            return GestureDetector(
                                              onTap: () => _submitSearch(item),
                                              onLongPress: () {
                                                HapticFeedback.mediumImpact();
                                                setOverlayState(() {
                                                  _itemSelectedForDelete =
                                                      isSelected ? null : item;
                                                });
                                              },
                                              child: AnimatedContainer(
                                                duration: const Duration(
                                                  milliseconds: 180,
                                                ),
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: 14.w,
                                                  vertical: 7.h,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: isSelected
                                                      ? GiftPoseColors
                                                          .primaryColor
                                                      : inputBgColor,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        20.r,
                                                      ),
                                                  border: Border.all(
                                                    color: isSelected
                                                        ? GiftPoseColors
                                                            .primaryColor
                                                        : borderColor,
                                                  ),
                                                ),
                                                child: Text(
                                                  item,
                                                  style: TextStyle(
                                                    fontFamily: 'Urbanist',
                                                    fontSize: 12.5.sp,
                                                    fontWeight: FontWeight.w500,
                                                    color: isSelected
                                                        ? Colors.white
                                                        : primaryTextColor,
                                                  ),
                                                ),
                                              ),
                                            );
                                          }).toList(),
                                        ),

                                      // Item deletion popup card
                                      if (_itemSelectedForDelete != null) ...[
                                        YMargin(12.h),
                                        Container(
                                          padding: EdgeInsets.all(12.r),
                                          decoration: BoxDecoration(
                                            color: inputBgColor,
                                            borderRadius: BorderRadius.circular(
                                              12.r,
                                            ),
                                            border: Border.all(
                                              color: borderColor,
                                            ),
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Expanded(
                                                    child: RichText(
                                                      text: TextSpan(
                                                        text: "Clear ",
                                                        style: TextStyle(
                                                          fontFamily:
                                                              'Urbanist',
                                                          fontSize: 12.5.sp,
                                                          color:
                                                              primaryTextColor,
                                                        ),
                                                        children: [
                                                          TextSpan(
                                                            text:
                                                                '"$_itemSelectedForDelete"',
                                                            style:
                                                                const TextStyle(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w600,
                                                                ),
                                                          ),
                                                          const TextSpan(
                                                            text:
                                                                " from your history",
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                  GestureDetector(
                                                    onTap: () {
                                                      setOverlayState(() {
                                                        _itemSelectedForDelete =
                                                            null;
                                                      });
                                                    },
                                                    child: Icon(
                                                      Icons.close,
                                                      size: 16.r,
                                                      color: secondaryTextColor,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              YMargin(8.h),
                                              GestureDetector(
                                                onTap: () async {
                                                  final item =
                                                      _itemSelectedForDelete!;
                                                  final updated =
                                                      await SearchHistoryService
                                                          .instance
                                                          .removeQuery(item);
                                                  _searchHistory = updated;
                                                  _itemSelectedForDelete = null;
                                                  setOverlayState(() {});
                                                  setState(() {});
                                                },
                                                child: Text(
                                                  "Clear",
                                                  style: TextStyle(
                                                    fontFamily: 'Urbanist',
                                                    fontSize: 12.5.sp,
                                                    fontWeight: FontWeight.w600,
                                                    color: GiftPoseColors
                                                        .primaryColor,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],

                                      // Help tooltip bubble
                                      if (!_hasSeenLongPressTooltip &&
                                          _searchHistory.isNotEmpty &&
                                          _itemSelectedForDelete == null) ...[
                                        YMargin(12.h),
                                        Container(
                                          padding: EdgeInsets.all(12.r),
                                          decoration: BoxDecoration(
                                            color: GiftPoseColors.primaryColor,
                                            borderRadius: BorderRadius.circular(
                                              12.r,
                                            ),
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                "Press and hold on a search item to remove it from history",
                                                style: TextStyle(
                                                  fontFamily: 'Urbanist',
                                                  fontSize: 12.sp,
                                                  fontWeight: FontWeight.w500,
                                                  color: Colors.white,
                                                ),
                                              ),
                                              YMargin(8.h),
                                              Align(
                                                alignment: Alignment.centerLeft,
                                                child: GestureDetector(
                                                  onTap: () async {
                                                    await SearchHistoryService
                                                        .instance
                                                        .setSeenLongPressTooltip();
                                                    _hasSeenLongPressTooltip =
                                                        true;
                                                    setOverlayState(() {});
                                                  },
                                                  child: Container(
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                          horizontal: 14.w,
                                                          vertical: 6.h,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: Colors.white,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            8.r,
                                                          ),
                                                    ),
                                                    child: Text(
                                                      "Got It",
                                                      style: TextStyle(
                                                        fontFamily: 'Urbanist',
                                                        fontSize: 12.sp,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: GiftPoseColors
                                                            .primaryColor,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHighlightedText(String fullText, String query, bool isDark) {
    final lowerFull = fullText.toLowerCase();
    final lowerQuery = query.toLowerCase();
    final index = lowerFull.indexOf(lowerQuery);

    if (index == -1) {
      return Text(
        fullText,
        style: TextStyle(
          fontFamily: 'Urbanist',
          fontSize: 13.5.sp,
          fontWeight: FontWeight.w400,
          color: isDark ? Colors.white : const Color(0xFF111827),
        ),
      );
    }

    final before = fullText.substring(0, index);
    final match = fullText.substring(index, index + query.length);
    final after = fullText.substring(index + query.length);

    return RichText(
      text: TextSpan(
        style: TextStyle(
          fontFamily: 'Urbanist',
          fontSize: 13.5.sp,
          fontWeight: FontWeight.w400,
          color: isDark ? Colors.white70 : const Color(0xFF4B5563),
        ),
        children: [
          TextSpan(text: before),
          TextSpan(
            text: match,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : const Color(0xFF111827),
            ),
          ),
          TextSpan(text: after),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    searchCtrl.dispose();
    _searchFocus.dispose();
    _debounceTimer?.cancel();
    removeOverlay();
    _overlayAnimController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) {
      context.read<DashboardViewmodel>().loadNextPage();
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.8); // Load more at 80% scroll
  }

  void _showAccountRequiredModal(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return Container(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 28.h),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF4B5563)
                      : const Color(0xFFE5E7EB),
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
              YMargin(20.h),
              Assets.images.logo.image(
                height: 52.h,
                width: 52.w,
                fit: BoxFit.contain,
              ),
              YMargin(16.h),
              Text(
                "Account Required".tr(context),
                style: TextStyle(
                  fontFamily: 'Urbanist',
                  fontSize: 19.sp,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.2,
                  color: isDark ? Colors.white : const Color(0xFF111827),
                ),
              ),
              YMargin(8.h),
              Text(
                "You need to have an account attached to your location to post or upload items on GiftPose."
                    .tr(context),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Urbanist',
                  fontSize: 13.5.sp,
                  fontWeight: FontWeight.w400,
                  height: 1.45,
                  color: isDark
                      ? const Color(0xFF9CA3AF)
                      : const Color(0xFF6B7280),
                ),
              ),
              YMargin(28.h),
              GiftPoseButton(
                title: "Create an Account".tr(context),
                height: 50.h,
                borderRadius: 12.r,
                fontSize: 15.sp,
                backgroundColor: GiftPoseColors.primaryColor,
                textColor: Colors.white,
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.pushNamed(context, AppRoutes.createAccountPage);
                },
              ),
              YMargin(12.h),
              InkWell(
                borderRadius: BorderRadius.circular(12.r),
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.pushNamed(context, AppRoutes.siginInPage);
                },
                child: Container(
                  height: 50.h,
                  width: double.infinity,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF121212) : Colors.white,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: isDark
                          ? const Color(0xFF374151)
                          : const Color(0xFFE5E7EB),
                      width: 1.2,
                    ),
                  ),
                  child: Text(
                    "Log In".tr(context),
                    style: TextStyle(
                      fontFamily: 'Urbanist',
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : const Color(0xFF111827),
                    ),
                  ),
                ),
              ),
              YMargin(16.h),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryTextColor = isDark ? Colors.white : const Color(0xFF111827);
    final secondaryTextColor =
        isDark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280);

    return GiftPoseBaseScaffold(
      showAppBar: false,
      includeHorizontalPadding: false,
      includeVerticalPadding: false,
      hasGradient: false,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: GestureDetector(
        onTapDown: (_) => setState(() => _postBtnPressed = true),
        onTapUp: (_) => setState(() => _postBtnPressed = false),
        onTapCancel: () => setState(() => _postBtnPressed = false),
        onTap: () {
          HapticFeedback.lightImpact();
          final dashVM = context.read<DashboardViewmodel>();
          if (!dashVM.isLoggedIn) {
            _showAccountRequiredModal(context);
            return;
          }
          final reqVM = context.read<RequesterViewModel>();
          reqVM.resetPostState();
          final userLoc = dashVM.fetchItemsNearMeResponse.data?.userLocation;
          if (userLoc != null &&
              (userLoc.city.isNotEmpty || userLoc.postcode.isNotEmpty)) {
            final locName =
                userLoc.city.isNotEmpty ? userLoc.city : userLoc.postcode;
            reqVM.setLocation(locName, postcode: userLoc.postcode);
          }
          Navigator.push(
            context,
            PageRouteBuilder(
              transitionDuration: const Duration(milliseconds: 280),
              reverseTransitionDuration: const Duration(milliseconds: 240),
              pageBuilder: (context, animation, secondaryAnimation) =>
                  const PostAnItemScreen(),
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
                      begin: const Offset(0, 0.04),
                      end: Offset.zero,
                    ).animate(curved),
                    child: child,
                  ),
                );
              },
            ),
          );
        },
        child: AnimatedScale(
          scale: _postBtnPressed ? 0.94 : 1.0,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOutCubic,
          child: Container(
            height: 46.h,
            padding: EdgeInsets.symmetric(horizontal: 22.w),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF3ACD27), Color(0xFF28B417)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24.r),
              boxShadow: [
                BoxShadow(
                  color: GiftPoseColors.primaryColor.withValues(alpha: 0.38),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.add_rounded, color: Colors.white, size: 20.r),
                SizedBox(width: 6.w),
                Text(
                  "Post".tr(context),
                  style: TextStyle(
                    fontFamily: 'Urbanist',
                    fontSize: 14.5.sp,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.1,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      builder: (size) {
        return Consumer<DashboardViewmodel>(
          builder: (context, viewModel, child) {
            final bool isInitialLoading =
                isApiResponseLoading(viewModel.fetchItemsNearMeResponse) &&
                    viewModel.items.isEmpty;

            return LogoLoadingOverlay(
              isLoading: isInitialLoading,
              child: Container(
                decoration: BoxDecoration(
                  gradient: isDark
                      ? null
                      : LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            GiftPoseColors.primaryColor.withValues(alpha: 0.05),
                            Colors.transparent,
                          ],
                          stops: const [0.0, 0.28],
                        ),
                ),
                child: SafeArea(
                  bottom: false,
                  child: RefreshIndicator(
                  onRefresh: viewModel.refreshItems,
                  color: GiftPoseColors.primaryColor,
                  child: Column(
                    children: [
                      YMargin(10.h),

                    // Unified Header Row: User Profile + Welcome | Search Icon, Grid/List Toggle, Notifications
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () {
                                viewModel.miles =
                                    viewModel
                                        .fetchItemsNearMeResponse
                                        .data
                                        ?.userLocation
                                        .setMile ??
                                    15;
                                HapticFeedback.lightImpact();
                                Navigator.pushNamed(
                                  context,
                                  AppRoutes.settingsPage,
                                );
                              },
                              child: Row(
                                children: [
                                  Container(
                                    width: 38.r,
                                    height: 38.r,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: viewModel.isLoggedIn
                                          ? GiftPoseColors.primaryColor
                                          : (isDark
                                              ? const Color(0xFF1E1E1E)
                                              : const Color(0xFFE5ECF9)),
                                      border: Border.all(
                                        color: GiftPoseColors.primaryColor
                                            .withValues(alpha: 0.35),
                                        width: 1.2,
                                      ),
                                    ),
                                    child: Center(
                                      child: viewModel.isLoggedIn &&
                                              ((viewModel.currentUser?.user
                                                          ?.fullname
                                                          .isNotEmpty ??
                                                      false) ||
                                                  (viewModel.currentUser?.user
                                                          ?.username
                                                          .isNotEmpty ??
                                                      false))
                                          ? Text(
                                              getInitials(
                                                (viewModel.currentUser?.user
                                                            ?.fullname
                                                            .isNotEmpty ??
                                                        false)
                                                    ? viewModel.currentUser!
                                                        .user!.fullname
                                                    : viewModel.currentUser!
                                                        .user!.username,
                                              ),
                                              style: TextStyle(
                                                fontFamily: 'Urbanist',
                                                fontSize: 13.sp,
                                                fontWeight: FontWeight.w600,
                                                color: Colors.white,
                                              ),
                                            )
                                          : Icon(
                                              Icons.person_rounded,
                                              size: 19.r,
                                              color: isDark
                                                  ? Colors.white
                                                  : GiftPoseColors.primaryColor,
                                            ),
                                    ),
                                  ),
                                  SizedBox(width: 10.w),
                                  Expanded(
                                    child: Builder(
                                      builder: (context) {
                                        if (!viewModel.isLoggedIn) {
                                          return Text(
                                            "Dashboard".tr(context),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontFamily: 'Urbanist',
                                              fontSize: 16.sp,
                                              fontWeight: FontWeight.w600,
                                              letterSpacing: -0.2,
                                              color: primaryTextColor,
                                            ),
                                          );
                                        }
                                        final rawName = (viewModel.currentUser
                                                    ?.user?.fullname
                                                    .isNotEmpty ??
                                                false)
                                            ? viewModel
                                                .currentUser!.user!.fullname
                                            : ((viewModel.currentUser?.user
                                                        ?.username.isNotEmpty ??
                                                    false)
                                                ? viewModel
                                                    .currentUser!.user!.username
                                                : "User");
                                        final firstName = rawName
                                            .trim()
                                            .split(RegExp(r'\s+'))
                                            .first;
                                        return Text.rich(
                                          TextSpan(
                                            children: [
                                              TextSpan(
                                                text:
                                                    "${'Welcome'.tr(context)} ",
                                                style: TextStyle(
                                                  fontFamily: 'Urbanist',
                                                  fontSize: 15.5.sp,
                                                  fontWeight: FontWeight.w400,
                                                  letterSpacing: -0.2,
                                                  color: secondaryTextColor,
                                                ),
                                              ),
                                              TextSpan(
                                                text: firstName,
                                                style: TextStyle(
                                                  fontFamily: 'Urbanist',
                                                  fontSize: 15.5.sp,
                                                  fontWeight: FontWeight.w600,
                                                  letterSpacing: -0.2,
                                                  color: primaryTextColor,
                                                ),
                                              ),
                                            ],
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // 1. Search Icon (Opens Covered Search Overlay)
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  _openSearchOverlay(viewModel);
                                },
                                child: Container(
                                  width: 36.r,
                                  height: 36.r,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? const Color(0xFF141414)
                                        : Colors.white,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isDark
                                          ? Colors.transparent
                                          : const Color(0xFFE5E7EB),
                                      width: 1,
                                    ),
                                    boxShadow: isDark
                                        ? null
                                        : [
                                            BoxShadow(
                                              color: Colors.black.withValues(alpha: 0.04),
                                              blurRadius: 6,
                                              offset: const Offset(0, 2),
                                            ),
                                          ],
                                  ),
                                  child: Assets.icons.search.svg(
                                    width: 17.r,
                                    height: 17.r,
                                    color: primaryTextColor,
                                  ),
                                ),
                              ),
                              SizedBox(width: 8.w),

                              // 2. Animated Grid / List Toggle Icon
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  setState(() {
                                    isList = !isList;
                                  });
                                },
                                child: Container(
                                  width: 36.r,
                                  height: 36.r,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? const Color(0xFF141414)
                                        : Colors.white,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isDark
                                          ? Colors.transparent
                                          : const Color(0xFFE5E7EB),
                                      width: 1,
                                    ),
                                    boxShadow: isDark
                                        ? null
                                        : [
                                            BoxShadow(
                                              color: Colors.black.withValues(alpha: 0.04),
                                              blurRadius: 6,
                                              offset: const Offset(0, 2),
                                            ),
                                          ],
                                  ),
                                  child: AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 220),
                                    transitionBuilder: (child, anim) =>
                                        ScaleTransition(
                                          scale: anim,
                                          child: FadeTransition(
                                            opacity: anim,
                                            child: child,
                                          ),
                                        ),
                                    child: isList
                                        ? Assets.icons.grid.svg(
                                            key: const ValueKey('grid_icon'),
                                            width: 16.5.r,
                                            height: 16.5.r,
                                            color: primaryTextColor,
                                          )
                                        : Assets.icons.hamburger.svg(
                                            key: const ValueKey('list_icon'),
                                            width: 16.5.r,
                                            height: 13.r,
                                            color: primaryTextColor,
                                          ),
                                  ),
                                ),
                              ),
                              SizedBox(width: 8.w),

                              // 3. Notification Bell Icon
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () {
                                  HapticFeedback.lightImpact();
                                  Navigator.pushNamed(
                                    context,
                                    AppRoutes.notificationsPage,
                                  );
                                },
                                child: Container(
                                  width: 36.r,
                                  height: 36.r,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? const Color(0xFF141414)
                                        : Colors.white,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isDark
                                          ? Colors.transparent
                                          : const Color(0xFFE5E7EB),
                                      width: 1,
                                    ),
                                    boxShadow: isDark
                                        ? null
                                        : [
                                            BoxShadow(
                                              color: Colors.black.withValues(alpha: 0.04),
                                              blurRadius: 6,
                                              offset: const Offset(0, 2),
                                            ),
                                          ],
                                  ),
                                  child: Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      Assets.icons.notificationIcon.svg(
                                        width: 17.5.r,
                                        height: 17.5.r,
                                        color: primaryTextColor,
                                      ),
                                      if ((viewModel
                                                  .fetchNotificationResponse
                                                  .data
                                                  ?.data
                                                  .unreadCount ??
                                              0) >
                                          0)
                                        Positioned(
                                          right: -4,
                                          top: -4,
                                          child: Container(
                                            padding: const EdgeInsets.all(3),
                                            decoration: const BoxDecoration(
                                              color: Color(0xFFEF4444),
                                              shape: BoxShape.circle,
                                            ),
                                            constraints: const BoxConstraints(
                                              minWidth: 14,
                                              minHeight: 14,
                                            ),
                                            child: Center(
                                              child: Text(
                                                (viewModel
                                                            .fetchNotificationResponse
                                                            .data
                                                            ?.data
                                                            .unreadCount ??
                                                        0)
                                                    .toString(),
                                                style: const TextStyle(
                                                  fontFamily: 'Urbanist',
                                                  color: Colors.white,
                                                  fontSize: 8.5,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          ),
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

                    YMargin(14.h),

                    // Sleek Location Selector Pill
                    GestureDetector(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                PostcodeScreen(fromDashboard: true),
                          ),
                        );
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14.w,
                          vertical: 6.5.h,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF141414)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(20.r),
                          border: Border.all(
                            color: isDark
                                ? const Color(0xFF262626)
                                : const Color(0xFFE5E7EB),
                            width: 1,
                          ),
                          boxShadow: isDark
                              ? null
                              : [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.04),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Assets.icons.location.svg(
                              width: 14.r,
                              height: 14.r,
                              color: GiftPoseColors.primaryColor,
                            ),
                            SizedBox(width: 6.w),
                            Text(
                              viewModel
                                      .fetchItemsNearMeResponse
                                      .data
                                      ?.userLocation
                                      .postcode ??
                                  "Update Location",
                              style: TextStyle(
                                fontFamily: 'Urbanist',
                                fontSize: 12.5.sp,
                                fontWeight: FontWeight.w500,
                                letterSpacing: -0.1,
                                color: primaryTextColor,
                              ),
                            ),
                            SizedBox(width: 5.w),
                            Assets.icons.down.svg(
                              width: 10.r,
                              height: 10.r,
                              color: secondaryTextColor,
                            ),
                          ],
                        ),
                      ),
                    ),

                    YMargin(14.h),

                    // Notification Alert Card Banner
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: GestureDetector(
                        onTapDown: (_) => setState(() => _bannerPressed = true),
                        onTapUp: (_) => setState(() => _bannerPressed = false),
                        onTapCancel: () =>
                            setState(() => _bannerPressed = false),
                        onTap: () {
                          viewModel.fetchAlertCategory();
                          HapticFeedback.lightImpact();
                          Navigator.pushNamed(
                            context,
                            AppRoutes.notificationsAlert,
                          );
                        },
                        child: AnimatedScale(
                          scale: _bannerPressed ? 0.985 : 1.0,
                          duration: const Duration(milliseconds: 120),
                          curve: Curves.easeOutCubic,
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(
                              horizontal: 14.w,
                              vertical: 12.h,
                            ),
                            decoration: BoxDecoration(
                              gradient: isDark
                                  ? null
                                  : const LinearGradient(
                                      colors: [Color(0xFFF0FDF4), Color(0xFFE6F9EE)],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                              color: isDark ? const Color(0xFF141414) : null,
                              borderRadius: BorderRadius.circular(16.r),
                              border: Border.all(
                                color: isDark
                                    ? const Color(0xFF242424)
                                    : const Color(0xFFD1FAE5),
                                width: 1.2,
                              ),
                              boxShadow: isDark
                                  ? null
                                  : [
                                      BoxShadow(
                                        color: GiftPoseColors.primaryColor.withValues(alpha: 0.08),
                                        blurRadius: 12,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 40.r,
                                  height: 40.r,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        GiftPoseColors.primaryColor,
                                        const Color(0xFF28B417),
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: GiftPoseColors.primaryColor.withValues(alpha: 0.28),
                                        blurRadius: 8,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: Icon(
                                      Icons.notifications_rounded,
                                      color: Colors.white,
                                      size: 20.r,
                                    ),
                                  ),
                                ),
                                XMargin(12.w),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Get notified on items of interest".tr(
                                          context,
                                        ),
                                        style: TextStyle(
                                          fontFamily: 'Urbanist',
                                          fontSize: 13.5.sp,
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: -0.15,
                                          color: primaryTextColor,
                                        ),
                                      ),
                                      YMargin(3.h),
                                      Text(
                                        (() {
                                          final response =
                                              viewModel.fetchAlertListResponse;
                                          final list = response.data?.data;
                                          if (list == null || list.isEmpty) {
                                            return "You are currently receiving all alerts. Click to get alerts ONLY for gifts you want to find."
                                                .tr(context);
                                          }
                                          final keywords = list.first.keywords;
                                          if (keywords.isEmpty) {
                                            return "You are currently receiving all alerts. Click to get alerts ONLY for gifts you want to find."
                                                .tr(context);
                                          }
                                          return "${"Active".tr(context)}: ${keywords.join(", ")}";
                                        })(),
                                        style: TextStyle(
                                          fontFamily: 'Urbanist',
                                          fontSize: 11.5.sp,
                                          fontWeight: FontWeight.w400,
                                          color: secondaryTextColor,
                                          height: 1.35,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(width: 6.w),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  size: 20.r,
                                  color: secondaryTextColor,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    YMargin(6.h),

                    // Content Area (Animated Switcher between Grid and List)
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 280),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder: (child, animation) {
                          return FadeTransition(
                            opacity: animation,
                            child: ScaleTransition(
                              scale: Tween<double>(
                                begin: 0.985,
                                end: 1.0,
                              ).animate(animation),
                              child: child,
                            ),
                          );
                        },
                        child: _buildContent(viewModel),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        },
      );
    },
    );
  }

  Widget _buildContent(DashboardViewmodel viewModel) {
    final List<FetchItemsNearMeData> displayItems = viewModel.items;

    // Handle loading state
    if (isApiResponseLoading(viewModel.fetchItemsNearMeResponse) &&
        viewModel.items.isEmpty) {
      return const Center(
        key: ValueKey('loading_state'),
        child: LogoLoadingWidget(size: 76),
      );
    }

    // Handle error state
    if (isApiResponseError(viewModel.fetchItemsNearMeResponse) &&
        viewModel.items.isEmpty) {
      return Center(
        key: const ValueKey('error_state'),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline_rounded, size: 44.r, color: Colors.red),
            YMargin(12.h),
            Text(
              'Unable to load items'.tr(context),
              style: TextStyle(
                fontFamily: 'Urbanist',
                fontSize: 15.sp,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            YMargin(14.h),
            ElevatedButton(
              onPressed: () => viewModel.refreshItems(),
              style: ElevatedButton.styleFrom(
                backgroundColor: GiftPoseColors.primaryColor,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
              child: Text(
                'Retry'.tr(context),
                style: TextStyle(
                  fontFamily: 'Urbanist',
                  fontSize: 13.5.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    }

    // Handle empty state
    if (displayItems.isEmpty) {
      return Center(
        key: const ValueKey('empty_state'),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 44.r,
              color: Colors.grey.shade500,
            ),
            YMargin(12.h),
            Text(
              'No items found'.tr(context),
              style: TextStyle(
                fontFamily: 'Urbanist',
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            YMargin(6.h),
            Text(
              'Try adjusting your search or location'.tr(context),
              style: TextStyle(
                fontFamily: 'Urbanist',
                fontSize: 13.sp,
                fontWeight: FontWeight.w400,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
      );
    }

    final defaultLocation = UserLocation(
      deviceId: viewModel.deviceId ?? "",
      postcode: "Update Location",
      city: "",
      setMile: 15,
    );
    final userLocation =
        viewModel.fetchItemsNearMeResponse.data?.userLocation ??
        defaultLocation;

    // Show grid or list with pagination
    if (isList) {
      return ListViewWidget(
        key: const ValueKey('list_view_feed'),
        scrollController: _scrollController,
        userLocation: userLocation,
        hasReachedMax: viewModel.hasReachedMax,
        isLoadingMore: viewModel.isLoadingMore,
        items: displayItems,
      );
    } else {
      return CategoryGrid(
        key: const ValueKey('grid_view_feed'),
        userLocation: userLocation,
        scrollController: _scrollController,
        items: displayItems,
        hasReachedMax: viewModel.hasReachedMax,
        isLoadingMore: viewModel.isLoadingMore,
        crossAxisCount: 2,
        childAspectRatio: 0.76,
        spacing: 14.w,
      );
    }
  }
}

class CategoryProducts {
  final AssetGenImage icon;
  final String name;
  final String location;

  CategoryProducts({
    required this.icon,
    required this.name,
    required this.location,
  });
}

final List<CategoryProducts> categories = [
  CategoryProducts(
    icon: Assets.images.dash1,
    name: 'Phones',
    location: "United Kingdom",
  ),
  CategoryProducts(
    icon: Assets.images.dash2,
    name: 'Phone Accessories',
    location: "United Kingdom",
  ),
  CategoryProducts(
    icon: Assets.images.dash3,
    name: 'Neatly Used Shoes ',
    location: "United Kingdom",
  ),
  CategoryProducts(
    icon: Assets.images.dash4,
    name: 'Neatly Used Shoes ',
    location: "United Kingdom",
  ),
];
