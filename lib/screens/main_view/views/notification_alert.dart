import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:giftpose/gen/assets.gen.dart';
import 'package:giftpose/screens/main_view/viewmodels/dashboard_viewmodel.dart';
import 'package:giftpose/screens/main_view/widgets/premium_feature_modal.dart';
import 'package:giftpose/screens/onboarding/models/alert_sub_category_list_response.dart';
import 'package:giftpose/screens/onboarding/models/alerts_category_list_response.dart';
import 'package:giftpose/services/network_services/network_response.dart';
import 'package:giftpose/utils/widgets/giftpose_toast.dart';
import 'package:giftpose/utils/localization_provider.dart';
import 'package:giftpose/utils/widgets/Giftpose_basescafold.dart';
import 'package:giftpose/utils/widgets/spacing.dart';
import 'package:provider/provider.dart';

class NotificationAlert extends StatefulWidget {
  const NotificationAlert({super.key});

  @override
  State<NotificationAlert> createState() => _NotificationAlertState();
}

class _NotificationAlertState extends State<NotificationAlert> {
  bool _smartAssistantEnabled = true;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();

  /// 0 = Browse Categories, 1 = My Alerts
  int _selectedTab = 0;

  /// Selected category index in the horizontal bar
  int _activeCategoryIndex = 0;

  Timer? _debounce;
  bool _isSaving = false;
  String _searchQuery = "";

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final vm = context.read<DashboardViewmodel>();

      await vm.loadCachedAlertsData();
      await vm.fetchAlertCategory();
      await vm.fetchAlertList();

      final categories = vm.fetchAlertCategoryResponse.data?.data.data ?? [];
      if (categories.isNotEmpty && mounted) {
        final initialIndex = (vm.selectedIndex >= 0 && vm.selectedIndex < categories.length)
            ? vm.selectedIndex
            : 0;

        setState(() {
          _activeCategoryIndex = initialIndex;
        });

        vm.selectOption(initialIndex);
        final selectedCat = categories[initialIndex];
        if (!vm.selectedCategory.contains(selectedCat.id)) {
          vm.selectedCategory.add(selectedCat.id);
        }
        await vm.fetchAlertSubCategory(categoryId: selectedCat.id);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onCategorySelected(int index, CategoryListData cat, DashboardViewmodel vm) {
    HapticFeedback.lightImpact();
    setState(() {
      _activeCategoryIndex = index;
    });
    vm.selectOption(index);
    if (!vm.selectedCategory.contains(cat.id)) {
      vm.selectedCategory.add(cat.id);
    }
    vm.fetchAlertSubCategory(categoryId: cat.id);
  }

  void _addCustomKeyword(String keyword, DashboardViewmodel vm) {
    final trimmed = keyword.trim();
    if (trimmed.isEmpty) return;

    HapticFeedback.mediumImpact();
    final added = vm.toggleKeyword(trimmed);
    if (added) {
      vm.scheduleAlertListSync();
      _searchController.clear();
      setState(() {
        _searchQuery = "";
      });
      _searchFocus.unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final backgroundColor = isDark ? const Color(0xFF0A0A0A) : const Color(0xFFF8F9FA);
    final surfaceColor = isDark ? const Color(0xFF141414) : Colors.white;
    final surfaceElevated = isDark ? const Color(0xFF1C1C1E) : const Color(0xFFF1F3F5);
    final borderColor = isDark ? const Color(0xFF262626) : const Color(0xFFE5E7EB);
    final textColor = isDark ? Colors.white : const Color(0xFF111827);
    final subTextColor = isDark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280);
    const brandGreen = Color(0xFF24B550);

    return Consumer<DashboardViewmodel>(
      builder: (context, vm, child) {
        final categories = vm.fetchAlertCategoryResponse.data?.data.data ?? [];
        final isLoadingCategories = isApiResponseLoading(vm.fetchAlertCategoryResponse) && categories.isEmpty;
        final maxKeywords = vm.isSubscribed ? 80 : 3;
        final usedKeywords = vm.selectedKeywords.length;

        return GiftPoseBaseScaffold(
          showAppBar: false,
          includeHorizontalPadding: false,
          includeVerticalPadding: false,
          backgroundColor: backgroundColor,
          builder: (size) {
            return SafeArea(
              bottom: false,
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () {
                  _searchFocus.unfocus();
                },
                child: Column(
                  children: [
                    // Top App Bar
                    _buildAppBar(context, vm, isDark, textColor, borderColor, surfaceColor, brandGreen, maxKeywords),

                    // Scrollable Content
                    Expanded(
                      child: RefreshIndicator(
                        color: brandGreen,
                        backgroundColor: surfaceColor,
                        onRefresh: () async {
                          await vm.fetchAlertCategory();
                          await vm.fetchAlertList();
                          if (categories.isNotEmpty && _activeCategoryIndex < categories.length) {
                            await vm.fetchAlertSubCategory(categoryId: categories[_activeCategoryIndex].id);
                          }
                        },
                        child: ListView(
                          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          children: [
                            YMargin(12.h),

                            // AI Smart Assistant & Quota Card
                            _buildSmartAssistantCard(context, vm, isDark, surfaceColor, surfaceElevated, borderColor, textColor, subTextColor, brandGreen, maxKeywords, usedKeywords),

                            YMargin(14.h),

                            // Search / Custom Keyword Input
                            _buildSearchSection(context, vm, isDark, surfaceColor, borderColor, textColor, subTextColor, brandGreen),

                            // Autocomplete / Search Suggestions (if query present)
                            if (_searchQuery.isNotEmpty) ...[
                              YMargin(8.h),
                              _buildSearchSuggestions(context, vm, isDark, surfaceColor, borderColor, textColor, subTextColor, brandGreen),
                            ],

                            // Active Keywords Live Horizontal Ribbon
                            if (vm.selectedKeywords.isNotEmpty) ...[
                              YMargin(14.h),
                              _buildActiveKeywordsRibbon(context, vm, isDark, surfaceColor, borderColor, textColor, subTextColor, brandGreen),
                            ],

                            YMargin(16.h),

                            // Segmented Navigation Tabs: Browse Categories vs My Active Alerts
                            _buildSegmentedTabs(context, vm, isDark, surfaceElevated, borderColor, textColor, subTextColor, brandGreen),

                            YMargin(16.h),

                            // Tab Body Content
                            if (_selectedTab == 0)
                              _buildBrowseCategoriesTab(context, vm, categories, isLoadingCategories, isDark, surfaceColor, surfaceElevated, borderColor, textColor, subTextColor, brandGreen)
                            else
                              _buildMyAlertsTab(context, vm, isDark, surfaceColor, surfaceElevated, borderColor, textColor, subTextColor, brandGreen, maxKeywords),

                            YMargin(100.h), // Spacing for floating bottom bar
                          ],
                        ),
                      ),
                    ),

                    // Bottom Floating Action Dock
                    _buildBottomActionDock(context, vm, isDark, surfaceColor, borderColor, textColor, brandGreen),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  /// App Bar Header
  Widget _buildAppBar(
    BuildContext context,
    DashboardViewmodel vm,
    bool isDark,
    Color textColor,
    Color borderColor,
    Color surfaceColor,
    Color brandGreen,
    int maxKeywords,
  ) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        border: Border(bottom: BorderSide(color: borderColor.withValues(alpha: 0.5), width: 0.5)),
      ),
      child: Row(
        children: [
          // Back Button
          InkWell(
            onTap: () {
              HapticFeedback.lightImpact();
              Navigator.pop(context);
            },
            borderRadius: BorderRadius.circular(24.r),
            child: Container(
              width: 40.r,
              height: 40.r,
              decoration: BoxDecoration(
                color: surfaceColor,
                shape: BoxShape.circle,
                border: Border.all(color: borderColor),
              ),
              child: Icon(
                Icons.chevron_left_rounded,
                size: 26.r,
                color: textColor,
              ),
            ),
          ),

          XMargin(12.w),

          // Title & Subtitle
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Notification Alerts".tr(context),
                  style: TextStyle(
                    fontFamily: 'Urbanist',
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  ),
                ),
                Text(
                  "Get instantly notified when items drop".tr(context),
                  style: TextStyle(
                    fontFamily: 'Urbanist',
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.w500,
                    color: isDark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),

          // Active Counter Pill
          GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              setState(() => _selectedTab = 1);
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
              decoration: BoxDecoration(
                color: brandGreen.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(color: brandGreen.withValues(alpha: 0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 7.r,
                    height: 7.r,
                    decoration: const BoxDecoration(
                      color: Color(0xFF24B550),
                      shape: BoxShape.circle,
                    ),
                  ),
                  XMargin(6.w),
                  Text(
                    "${vm.selectedKeywords.length}/$maxKeywords",
                    style: TextStyle(
                      fontFamily: 'Urbanist',
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w700,
                      color: brandGreen,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// AI Smart Assistant & Quota Banner
  Widget _buildSmartAssistantCard(
    BuildContext context,
    DashboardViewmodel vm,
    bool isDark,
    Color surfaceColor,
    Color surfaceElevated,
    Color borderColor,
    Color textColor,
    Color subTextColor,
    Color brandGreen,
    int maxKeywords,
    int usedKeywords,
  ) {
    final double quotaProgress = (usedKeywords / maxKeywords).clamp(0.0, 1.0);

    return Container(
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          // AI Toggle Row
          Padding(
            padding: EdgeInsets.all(14.w),
            child: Row(
              children: [
                Container(
                  width: 38.r,
                  height: 38.r,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFFF59E0B).withValues(alpha: 0.2),
                        const Color(0xFFD97706).withValues(alpha: 0.1),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.4)),
                  ),
                  child: Icon(
                    Icons.auto_awesome_rounded,
                    color: const Color(0xFFF59E0B),
                    size: 20.r,
                  ),
                ),
                XMargin(12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            "Smart Assistant".tr(context),
                            style: TextStyle(
                              fontFamily: 'Urbanist',
                              fontSize: 14.5.sp,
                              fontWeight: FontWeight.w700,
                              color: textColor,
                            ),
                          ),
                          XMargin(6.w),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF59E0B).withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6.r),
                            ),
                            child: Text(
                              "AI",
                              style: TextStyle(
                                fontFamily: 'Urbanist',
                                fontSize: 9.5.sp,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFFD97706),
                              ),
                            ),
                          ),
                        ],
                      ),
                      YMargin(2.h),
                      Text(
                        "Notifies you of closely related items even if keywords differ".tr(context),
                        style: TextStyle(
                          fontFamily: 'Urbanist',
                          fontSize: 11.5.sp,
                          fontWeight: FontWeight.w500,
                          color: subTextColor,
                          height: 1.25,
                        ),
                      ),
                    ],
                  ),
                ),
                XMargin(8.w),
                CupertinoSwitch(
                  activeTrackColor: brandGreen,
                  value: _smartAssistantEnabled,
                  onChanged: (val) {
                    HapticFeedback.lightImpact();
                    setState(() => _smartAssistantEnabled = val);
                  },
                ),
              ],
            ),
          ),

          Divider(height: 1, thickness: 1, color: borderColor.withValues(alpha: 0.6)),

          // Quota & Pro Bar
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "$usedKeywords of $maxKeywords alerts active".tr(context),
                      style: TextStyle(
                        fontFamily: 'Urbanist',
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: textColor,
                      ),
                    ),
                    if (!vm.isSubscribed)
                      GestureDetector(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (context) => const PremiumFeaturesModal(),
                          );
                        },
                        child: Row(
                          children: [
                            Text(
                              "Unlock 80 with Pro".tr(context),
                              style: TextStyle(
                                fontFamily: 'Urbanist',
                                fontSize: 11.5.sp,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF10B981),
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 10.r,
                              color: const Color(0xFF10B981),
                            ),
                          ],
                        ),
                      )
                    else
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                        decoration: BoxDecoration(
                          color: brandGreen.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6.r),
                        ),
                        child: Text(
                          "PRO PLAN",
                          style: TextStyle(
                            fontFamily: 'Urbanist',
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w800,
                            color: brandGreen,
                          ),
                        ),
                      ),
                  ],
                ),
                YMargin(8.h),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8.r),
                  child: LinearProgressIndicator(
                    value: quotaProgress,
                    minHeight: 5.h,
                    backgroundColor: surfaceElevated,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      quotaProgress >= 1.0 ? Colors.amber.shade700 : brandGreen,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Search Bar Section
  Widget _buildSearchSection(
    BuildContext context,
    DashboardViewmodel vm,
    bool isDark,
    Color surfaceColor,
    Color borderColor,
    Color textColor,
    Color subTextColor,
    Color brandGreen,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: _searchFocus.hasFocus ? brandGreen : borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.15 : 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        focusNode: _searchFocus,
        style: TextStyle(
          fontFamily: 'Urbanist',
          fontSize: 14.sp,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
        textInputAction: TextInputAction.done,
        onSubmitted: (val) {
          _addCustomKeyword(val, vm);
        },
        onChanged: (val) {
          final trimmed = val.trim();
          setState(() {
            _searchQuery = trimmed;
          });

          _debounce?.cancel();
          if (trimmed.length >= 2) {
            _debounce = Timer(const Duration(milliseconds: 250), () {
              vm.searchPrediction(context: context, keywords: [trimmed]);
            });
          }
        },
        decoration: InputDecoration(
          hintText: "Search keywords or add a custom alert...".tr(context),
          hintStyle: TextStyle(
            fontFamily: 'Urbanist',
            fontSize: 13.5.sp,
            fontWeight: FontWeight.w500,
            color: subTextColor,
          ),
          prefixIcon: Padding(
            padding: EdgeInsets.all(12.r),
            child: Assets.icons.search.svg(
              color: _searchFocus.hasFocus ? brandGreen : subTextColor,
              width: 18.r,
              height: 18.r,
            ),
          ),
          suffixIcon: _searchController.text.isNotEmpty
              ? GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    _searchController.clear();
                    setState(() {
                      _searchQuery = "";
                    });
                  },
                  child: Icon(
                    Icons.cancel_rounded,
                    size: 18.r,
                    color: subTextColor,
                  ),
                )
              : null,
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 13.h),
        ),
      ),
    );
  }

  /// Live Search Suggestions & Custom Keyword Addition
  Widget _buildSearchSuggestions(
    BuildContext context,
    DashboardViewmodel vm,
    bool isDark,
    Color surfaceColor,
    Color borderColor,
    Color textColor,
    Color subTextColor,
    Color brandGreen,
  ) {
    final rawData = vm.searchPredictionResponse.data;
    final suggestions = <String>{
      if (rawData != null) ...[
        ...rawData.data.contents.map((c) => c.name),
        ...rawData.data.subcategories.map((s) => s.name),
        ...rawData.contents,
      ]
    }.where((s) => s.trim().isNotEmpty).toList();

    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Add custom keyword direct action
          InkWell(
            onTap: () {
              _addCustomKeyword(_searchQuery, vm);
            },
            borderRadius: BorderRadius.circular(10.r),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: brandGreen.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10.r),
                border: Border.all(color: brandGreen.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.add_circle_outline_rounded, size: 18.r, color: brandGreen),
                  XMargin(8.w),
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        text: "Add custom alert: ".tr(context),
                        style: TextStyle(
                          fontFamily: 'Urbanist',
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w500,
                          color: textColor,
                        ),
                        children: [
                          TextSpan(
                            text: '"$_searchQuery"',
                            style: TextStyle(
                              fontFamily: 'Urbanist',
                              fontSize: 13.5.sp,
                              fontWeight: FontWeight.w700,
                              color: brandGreen,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Icon(Icons.arrow_forward_rounded, size: 16.r, color: brandGreen),
                ],
              ),
            ),
          ),

          if (suggestions.isNotEmpty) ...[
            YMargin(10.h),
            Text(
              "Suggestions".tr(context),
              style: TextStyle(
                fontFamily: 'Urbanist',
                fontSize: 11.5.sp,
                fontWeight: FontWeight.w700,
                color: subTextColor,
              ),
            ),
            YMargin(6.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: suggestions.take(8).map((suggestion) {
                final isSelected = vm.selectedKeywords.contains(suggestion);
                return InkWell(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    vm.toggleKeyword(suggestion);
                    vm.scheduleAlertListSync();
                    _searchController.clear();
                    setState(() => _searchQuery = "");
                    _searchFocus.unfocus();
                  },
                  borderRadius: BorderRadius.circular(20.r),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                    decoration: BoxDecoration(
                      color: isSelected ? brandGreen.withValues(alpha: 0.15) : (isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF3F4F6)),
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(
                        color: isSelected ? brandGreen : borderColor,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isSelected) ...[
                          Icon(Icons.check_rounded, size: 13.r, color: brandGreen),
                          XMargin(4.w),
                        ],
                        Text(
                          suggestion,
                          style: TextStyle(
                            fontFamily: 'Urbanist',
                            fontSize: 12.5.sp,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                            color: isSelected ? brandGreen : textColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  /// Live Active Keywords Carousel/Ribbon
  Widget _buildActiveKeywordsRibbon(
    BuildContext context,
    DashboardViewmodel vm,
    bool isDark,
    Color surfaceColor,
    Color borderColor,
    Color textColor,
    Color subTextColor,
    Color brandGreen,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text(
                  "Active Alerts".tr(context),
                  style: TextStyle(
                    fontFamily: 'Urbanist',
                    fontSize: 13.5.sp,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  ),
                ),
                XMargin(6.w),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: brandGreen.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Text(
                    "${vm.selectedKeywords.length}",
                    style: TextStyle(
                      fontFamily: 'Urbanist',
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w700,
                      color: brandGreen,
                    ),
                  ),
                ),
              ],
            ),
            GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                vm.clearAllKeywords();
              },
              child: Text(
                "Clear all".tr(context),
                style: TextStyle(
                  fontFamily: 'Urbanist',
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.redAccent,
                ),
              ),
            ),
          ],
        ),
        YMargin(8.h),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: vm.selectedKeywords.map((kw) {
              return Container(
                margin: EdgeInsets.only(right: 8.w),
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: brandGreen.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(color: brandGreen.withValues(alpha: 0.35)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "#",
                      style: TextStyle(
                        fontFamily: 'Urbanist',
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w800,
                        color: brandGreen,
                      ),
                    ),
                    XMargin(4.w),
                    Text(
                      kw,
                      style: TextStyle(
                        fontFamily: 'Urbanist',
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.w700,
                        color: brandGreen,
                      ),
                    ),
                    XMargin(6.w),
                    GestureDetector(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        vm.toggleKeyword(kw);
                        vm.scheduleAlertListSync();
                      },
                      child: Container(
                        padding: EdgeInsets.all(2.r),
                        decoration: BoxDecoration(
                          color: brandGreen.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.close_rounded,
                          size: 13.r,
                          color: brandGreen,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  /// Segmented Switch: Browse Categories vs My Active Alerts
  Widget _buildSegmentedTabs(
    BuildContext context,
    DashboardViewmodel vm,
    bool isDark,
    Color surfaceElevated,
    Color borderColor,
    Color textColor,
    Color subTextColor,
    Color brandGreen,
  ) {
    return Container(
      padding: EdgeInsets.all(4.r),
      decoration: BoxDecoration(
        color: surfaceElevated,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: borderColor.withValues(alpha: 0.6)),
      ),
      child: Row(
        children: [
          // Browse Categories Tab
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() => _selectedTab = 0);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                padding: EdgeInsets.symmetric(vertical: 9.h),
                decoration: BoxDecoration(
                  color: _selectedTab == 0
                      ? (isDark ? const Color(0xFF222222) : Colors.white)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(11.r),
                  boxShadow: _selectedTab == 0
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          )
                        ]
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.grid_view_rounded,
                      size: 16.r,
                      color: _selectedTab == 0 ? brandGreen : subTextColor,
                    ),
                    XMargin(6.w),
                    Text(
                      "Browse Categories".tr(context),
                      style: TextStyle(
                        fontFamily: 'Urbanist',
                        fontSize: 13.sp,
                        fontWeight: _selectedTab == 0 ? FontWeight.w700 : FontWeight.w500,
                        color: _selectedTab == 0 ? textColor : subTextColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // My Alerts Tab
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() => _selectedTab = 1);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                padding: EdgeInsets.symmetric(vertical: 9.h),
                decoration: BoxDecoration(
                  color: _selectedTab == 1
                      ? (isDark ? const Color(0xFF222222) : Colors.white)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(11.r),
                  boxShadow: _selectedTab == 1
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          )
                        ]
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.notifications_active_outlined,
                      size: 16.r,
                      color: _selectedTab == 1 ? brandGreen : subTextColor,
                    ),
                    XMargin(6.w),
                    Text(
                      "My Alerts".tr(context),
                      style: TextStyle(
                        fontFamily: 'Urbanist',
                        fontSize: 13.sp,
                        fontWeight: _selectedTab == 1 ? FontWeight.w700 : FontWeight.w500,
                        color: _selectedTab == 1 ? textColor : subTextColor,
                      ),
                    ),
                    if (vm.selectedKeywords.isNotEmpty) ...[
                      XMargin(6.w),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.h),
                        decoration: BoxDecoration(
                          color: _selectedTab == 1 ? brandGreen : subTextColor.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Text(
                          "${vm.selectedKeywords.length}",
                          style: TextStyle(
                            fontFamily: 'Urbanist',
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Browse Categories Tab Content
  Widget _buildBrowseCategoriesTab(
    BuildContext context,
    DashboardViewmodel vm,
    List<CategoryListData> categories,
    bool isLoadingCategories,
    bool isDark,
    Color surfaceColor,
    Color surfaceElevated,
    Color borderColor,
    Color textColor,
    Color subTextColor,
    Color brandGreen,
  ) {
    if (isLoadingCategories) {
      return Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 40.h),
          child: CircularProgressIndicator(color: brandGreen),
        ),
      );
    }

    if (categories.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 40.h),
          child: Text(
            "No categories available".tr(context),
            style: TextStyle(
              fontFamily: 'Urbanist',
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: subTextColor,
            ),
          ),
        ),
      );
    }

    final isSubCategoryLoading = isApiResponseLoading(vm.fetchAlertSubCategoryResponse);
    final subcategories = vm.fetchAlertSubCategoryResponse.data?.data.subcategories ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Category Horizontal Selector Pills
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: List.generate(categories.length, (index) {
              final cat = categories[index];
              final isSelected = _activeCategoryIndex == index;

              return Padding(
                padding: EdgeInsets.only(right: 8.w),
                child: InkWell(
                  onTap: () => _onCategorySelected(index, cat, vm),
                  borderRadius: BorderRadius.circular(24.r),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? brandGreen
                          : (isDark ? const Color(0xFF191919) : Colors.white),
                      borderRadius: BorderRadius.circular(24.r),
                      border: Border.all(
                        color: isSelected ? brandGreen : borderColor,
                      ),
                    ),
                    child: Text(
                      cat.name,
                      style: TextStyle(
                        fontFamily: 'Urbanist',
                        fontSize: 13.sp,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                        color: isSelected
                            ? Colors.white
                            : (isDark ? Colors.white70 : const Color(0xFF374151)),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),

        YMargin(16.h),

        // Subcategories Content Area
        if (isSubCategoryLoading)
          Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 50.h),
              child: CircularProgressIndicator(color: brandGreen),
            ),
          )
        else if (subcategories.isEmpty)
          Container(
            padding: EdgeInsets.all(32.w),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: surfaceColor,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.layers_clear_outlined,
                  size: 40.r,
                  color: subTextColor.withValues(alpha: 0.6),
                ),
                YMargin(10.h),
                Text(
                  "No subcategories in this category".tr(context),
                  style: TextStyle(
                    fontFamily: 'Urbanist',
                    fontSize: 13.5.sp,
                    fontWeight: FontWeight.w500,
                    color: subTextColor,
                  ),
                ),
              ],
            ),
          )
        else
          ...subcategories.map((subcat) {
            return _buildSubcategoryCard(
              context,
              vm,
              subcat,
              isDark,
              surfaceColor,
              borderColor,
              textColor,
              subTextColor,
              brandGreen,
            );
          }),
      ],
    );
  }

  /// Individual Subcategory Card with its items as selectable chips
  Widget _buildSubcategoryCard(
    BuildContext context,
    DashboardViewmodel vm,
    Subcategory subcat,
    bool isDark,
    Color surfaceColor,
    Color borderColor,
    Color textColor,
    Color subTextColor,
    Color brandGreen,
  ) {
    final contents = subcat.contents;
    final selectedInGroupCount = contents.where((c) => vm.selectedKeywords.contains(c.name)).length;

    return Container(
      margin: EdgeInsets.only(bottom: 14.h),
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: selectedInGroupCount > 0 ? brandGreen.withValues(alpha: 0.35) : borderColor,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.15 : 0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Subcategory Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    subcat.name,
                    style: TextStyle(
                      fontFamily: 'Urbanist',
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
                  ),
                  if (selectedInGroupCount > 0) ...[
                    XMargin(6.w),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 1.h),
                      decoration: BoxDecoration(
                        color: brandGreen.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Text(
                        "$selectedInGroupCount selected",
                        style: TextStyle(
                          fontFamily: 'Urbanist',
                          fontSize: 10.5.sp,
                          fontWeight: FontWeight.w700,
                          color: brandGreen,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              // Select All in Group
              GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  final allSelected = selectedInGroupCount == contents.length;
                  for (final item in contents) {
                    if (allSelected) {
                      if (vm.selectedKeywords.contains(item.name)) {
                        vm.toggleKeyword(item.name);
                      }
                    } else {
                      if (!vm.selectedKeywords.contains(item.name)) {
                        final added = vm.toggleKeyword(item.name);
                        if (!added) break; // Reached limit
                      }
                    }
                  }
                  vm.scheduleAlertListSync();
                },
                child: Text(
                  selectedInGroupCount == contents.length
                      ? "Deselect all".tr(context)
                      : "Select all".tr(context),
                  style: TextStyle(
                    fontFamily: 'Urbanist',
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.w600,
                    color: brandGreen,
                  ),
                ),
              ),
            ],
          ),

          YMargin(12.h),

          // Chips Wrap
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: contents.map((content) {
              final name = content.name;
              final isSelected = vm.selectedKeywords.contains(name);

              return InkWell(
                onTap: () {
                  HapticFeedback.lightImpact();
                  final added = vm.toggleKeyword(name);
                  if (added) {
                    vm.scheduleAlertListSync();
                  }
                },
                borderRadius: BorderRadius.circular(20.r),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: EdgeInsets.symmetric(horizontal: 13.w, vertical: 7.h),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? brandGreen.withValues(alpha: 0.14)
                        : (isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF9FAFB)),
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(
                      color: isSelected ? brandGreen : borderColor,
                      width: isSelected ? 1.4 : 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isSelected) ...[
                        Icon(
                          Icons.check_circle_rounded,
                          size: 14.r,
                          color: brandGreen,
                        ),
                        XMargin(5.w),
                      ],
                      Text(
                        name,
                        style: TextStyle(
                          fontFamily: 'Urbanist',
                          fontSize: 12.5.sp,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? brandGreen : textColor,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  /// My Alerts Tab Content
  Widget _buildMyAlertsTab(
    BuildContext context,
    DashboardViewmodel vm,
    bool isDark,
    Color surfaceColor,
    Color surfaceElevated,
    Color borderColor,
    Color textColor,
    Color subTextColor,
    Color brandGreen,
    int maxKeywords,
  ) {
    if (vm.selectedKeywords.isEmpty) {
      return Container(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 48.h),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 64.r,
              height: 64.r,
              decoration: BoxDecoration(
                color: surfaceElevated,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.notifications_none_rounded,
                size: 32.r,
                color: subTextColor,
              ),
            ),
            YMargin(16.h),
            Text(
              "No Active Alerts Yet".tr(context),
              style: TextStyle(
                fontFamily: 'Urbanist',
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
                color: textColor,
              ),
            ),
            YMargin(6.h),
            Text(
              "Browse categories or use search to add items you want to be notified about.".tr(context),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Urbanist',
                fontSize: 12.5.sp,
                fontWeight: FontWeight.w500,
                color: subTextColor,
                height: 1.35,
              ),
            ),
            YMargin(18.h),
            ElevatedButton.icon(
              onPressed: () {
                HapticFeedback.lightImpact();
                setState(() => _selectedTab = 0);
              },
              icon: Icon(Icons.grid_view_rounded, size: 16.r, color: Colors.white),
              label: Text(
                "Browse Categories".tr(context),
                style: const TextStyle(
                  fontFamily: 'Urbanist',
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: brandGreen,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20.r),
                ),
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Active Keywords (${vm.selectedKeywords.length}/$maxKeywords)".tr(context),
                style: TextStyle(
                  fontFamily: 'Urbanist',
                  fontSize: 14.5.sp,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
              GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  vm.clearAllKeywords();
                },
                child: Text(
                  "Clear All".tr(context),
                  style: TextStyle(
                    fontFamily: 'Urbanist',
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.redAccent,
                  ),
                ),
              ),
            ],
          ),
          YMargin(6.h),
          Text(
            "You will be immediately notified whenever items matching these keywords are posted in your city.".tr(context),
            style: TextStyle(
              fontFamily: 'Urbanist',
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
              color: subTextColor,
              height: 1.3,
            ),
          ),
          YMargin(14.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 10.h,
            children: vm.selectedKeywords.map((kw) {
              return Container(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: brandGreen.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(24.r),
                  border: Border.all(color: brandGreen.withValues(alpha: 0.35)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "#",
                      style: TextStyle(
                        fontFamily: 'Urbanist',
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w800,
                        color: brandGreen,
                      ),
                    ),
                    XMargin(5.w),
                    Text(
                      kw,
                      style: TextStyle(
                        fontFamily: 'Urbanist',
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w700,
                        color: brandGreen,
                      ),
                    ),
                    XMargin(8.w),
                    GestureDetector(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        vm.toggleKeyword(kw);
                        vm.scheduleAlertListSync();
                      },
                      child: Container(
                        padding: EdgeInsets.all(2.r),
                        decoration: BoxDecoration(
                          color: brandGreen.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.close_rounded,
                          size: 14.r,
                          color: brandGreen,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  /// Bottom Floating Action Bar
  Widget _buildBottomActionDock(
    BuildContext context,
    DashboardViewmodel vm,
    bool isDark,
    Color surfaceColor,
    Color borderColor,
    Color textColor,
    Color brandGreen,
  ) {
    return Container(
      padding: EdgeInsets.only(
        left: 20.w,
        right: 20.w,
        top: 12.h,
        bottom: 24.h,
      ),
      decoration: BoxDecoration(
        color: surfaceColor.withValues(alpha: 0.95),
        border: Border(top: BorderSide(color: borderColor.withValues(alpha: 0.7))),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 50.h,
        child: ElevatedButton(
          onPressed: _isSaving
              ? null
              : () async {
                  HapticFeedback.heavyImpact();
                  setState(() => _isSaving = true);

                  try {
                    await vm.createNotificationAlerts(
                      context: context,
                      categories: vm.selectedCategory,
                      keywords: vm.selectedKeywords,
                      status: "Active",
                    );
                    await vm.fetchAlertList();
                    _searchController.clear();
                    if (!context.mounted) return;
                    CustomToast.show(
                      context: context,
                      message: "Alert preferences saved successfully".tr(context),
                    );
                  } catch (e) {
                    // Handled inside VM
                  } finally {
                    if (mounted) {
                      setState(() => _isSaving = false);
                    }
                  }
                },
          style: ElevatedButton.styleFrom(
            backgroundColor: brandGreen,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.r),
            ),
          ),
          child: _isSaving
              ? SizedBox(
                  width: 22.r,
                  height: 22.r,
                  child: const CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Colors.white,
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.check_circle_outline_rounded,
                      size: 20.r,
                      color: Colors.white,
                    ),
                    XMargin(8.w),
                    Text(
                      "Save Preferences".tr(context),
                      style: TextStyle(
                        fontFamily: 'Urbanist',
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
