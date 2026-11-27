import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:giftpose/screens/main_view/viewmodels/dashboard_viewmodel.dart';
import 'package:giftpose/screens/onboarding/models/alert_sub_category_list_response.dart';
import 'package:giftpose/screens/onboarding/models/alerts_category_list_response.dart';
import 'package:giftpose/screens/requester_flow/viewmodels/requester_viewmodel.dart';
import 'package:giftpose/utils/localization_provider.dart';
import 'package:giftpose/utils/theme/giftpose_text_style.dart';
import 'package:giftpose/utils/widgets/Giftpose_basescafold.dart';
import 'package:giftpose/utils/widgets/giftpose_button.dart';
import 'package:giftpose/utils/widgets/spacing.dart';

class _SubGroupItem {
  final String subcategoryName;
  final String? subcategoryId;
  final List<_ChipItem> chips;

  const _SubGroupItem({
    required this.subcategoryName,
    this.subcategoryId,
    required this.chips,
  });
}

class _ChipItem {
  final String label;
  final String subcategoryName;
  final String? subcategoryId;
  final String? contentName;
  final String? contentId;

  const _ChipItem({
    required this.label,
    required this.subcategoryName,
    this.subcategoryId,
    this.contentName,
    this.contentId,
  });
}

class EditCategoryView extends StatefulWidget {
  final String? currentCategory;
  final String? currentSubcategory;
  final Function(String category)? onCategorySelected;

  const EditCategoryView({
    super.key,
    this.currentCategory,
    this.currentSubcategory,
    this.onCategorySelected,
  });

  @override
  State<EditCategoryView> createState() => _EditCategoryViewState();
}

class _EditCategoryViewState extends State<EditCategoryView> {
  final TextEditingController _searchCtrl = TextEditingController();

  late String _selectedCategoryName;
  String? _selectedCategoryId;
  late String _selectedSubcategoryName;
  String? _selectedSubcategoryId;
  String? _selectedContentName;
  String? _selectedContentId;

  int _activeCategoryIndex = 0;
  bool _isLoadingSubcategories = false;
  final Map<String, List<Subcategory>> _subcategoriesCache = {};

  static const Map<String, List<String>> _fallbackTaxonomy = {
    "Electronics": [
      "Laptops",
      "Smartphones",
      "Tablets",
      "Monitors",
      "Headphones & Audio",
      "Cameras",
      "Gaming Consoles",
      "Chargers & Cables",
      "Smartwatches",
      "Printers & Scanners",
    ],
    "Furniture": [
      "Sofas & Couches",
      "Tables & Desks",
      "Chairs & Stools",
      "Beds & Mattresses",
      "Wardrobes & Storage",
      "Bookshelves",
      "TV Stands",
    ],
    "Clothing & Accessories": [
      "Men's Clothing",
      "Women's Clothing",
      "Shoes & Footwear",
      "Bags & Backpacks",
      "Jackets & Coats",
      "Watches & Jewelry",
      "Accessories",
    ],
    "Home & Kitchen": [
      "Cookware & Bakeware",
      "Tableware & Cutlery",
      "Bedding & Linens",
      "Home Decor",
      "Lamps & Lighting",
      "Rugs & Curtains",
      "Storage & Organization",
    ],
    "Appliances": [
      "Microwaves",
      "Kettles & Toasters",
      "Blenders & Mixers",
      "Vacuum Cleaners",
      "Irons & Steamers",
      "Coffee Makers",
      "Fans & Heaters",
    ],
    "Books & Media": [
      "Fiction Books",
      "Non-Fiction Books",
      "Textbooks & Education",
      "Children's Books",
      "Comics & Manga",
      "DVDs & Vinyl",
    ],
    "Baby & Kids": [
      "Baby Clothing",
      "Strollers & Car Seats",
      "Cribs & Nursery",
      "Baby Feeding",
      "Kids' Shoes",
    ],
    "Toys & Games": [
      "Board Games & Puzzles",
      "Action Figures & Dolls",
      "Building Blocks & LEGO",
      "Educational Toys",
      "Outdoor Toys",
    ],
    "Sports & Outdoors": [
      "Bicycles & Cycling",
      "Fitness & Gym Equipment",
      "Camping & Hiking",
      "Football & Team Sports",
      "Racket Sports",
    ],
    "Health & Beauty": [
      "Skincare",
      "Haircare & Styling",
      "Makeup & Cosmetics",
      "Mobility & Medical Aids",
      "Fragrances",
    ],
    "Garden & DIY": [
      "Hand Tools",
      "Power Tools",
      "Plants & Pots",
      "Garden Furniture",
      "Paint & Hardware",
    ],
    "Pet Supplies": [
      "Dog Supplies",
      "Cat Supplies",
      "Pet Beds & Crates",
      "Pet Toys & Bowls",
    ],
    "Musical Instruments": [
      "Guitars & Basses",
      "Keyboards & Pianos",
      "Drums & Percussion",
      "Studio & Audio Gear",
    ],
    "Art & Collectibles": [
      "Paintings & Prints",
      "Craft Supplies",
      "Antiques & Vintage",
      "Sculptures & Ceramics",
    ],
    "Office Supplies": [
      "Stationery",
      "Desk Organizers",
      "Office Chairs",
      "Whiteboards & Planners",
    ],
  };

  @override
  void initState() {
    super.initState();
    final reqVm = context.read<RequesterViewModel>();
    _selectedCategoryName =
        widget.currentCategory ?? reqVm.selectedCategory;
    _selectedCategoryId = reqVm.selectedCategoryId;
    _selectedSubcategoryName =
        widget.currentSubcategory ?? reqVm.selectedSubcategory;
    _selectedSubcategoryId = reqVm.selectedSubcategoryId;
    _selectedContentName =
        reqVm.selectedContent.isNotEmpty ? reqVm.selectedContent : null;
    _selectedContentId = reqVm.selectedContentId;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeCategories();
    });
  }

  Future<void> _initializeCategories() async {
    if (!mounted) return;
    final dashVm = context.read<DashboardViewmodel>();
    if (dashVm.fetchAlertCategoryResponse.data == null) {
      await dashVm.fetchAlertCategory();
    }
    if (!mounted) return;

    final List<CategoryListData> apiCats =
        dashVm.fetchAlertCategoryResponse.data?.data.data ?? [];
    if (apiCats.isNotEmpty) {
      final idx = apiCats.indexWhere(
        (c) =>
            c.name.toLowerCase().trim() ==
            _selectedCategoryName.toLowerCase().trim(),
      );
      if (idx != -1) {
        setState(() {
          _activeCategoryIndex = idx;
          _selectedCategoryId = apiCats[idx].id;
          _selectedCategoryName = apiCats[idx].name;
        });
        await _loadSubcategoriesFor(apiCats[idx].id);
      } else {
        setState(() {
          _activeCategoryIndex = 0;
        });
        await _loadSubcategoriesFor(apiCats.first.id);
      }
    } else {
      final fallbackKeys = _fallbackTaxonomy.keys.toList();
      final idx = fallbackKeys.indexWhere(
        (c) => c.toLowerCase() == _selectedCategoryName.toLowerCase(),
      );
      if (idx != -1) {
        setState(() {
          _activeCategoryIndex = idx;
        });
      }
    }
  }

  Future<void> _loadSubcategoriesFor(String categoryId) async {
    if (categoryId.isEmpty) return;
    if (_subcategoriesCache.containsKey(categoryId)) {
      if (mounted) setState(() {});
      return;
    }

    setState(() {
      _isLoadingSubcategories = true;
    });

    try {
      final dashVm = context.read<DashboardViewmodel>();
      await dashVm.fetchAlertSubCategory(categoryId: categoryId);
      final List<Subcategory> subs =
          dashVm.fetchAlertSubCategoryResponse.data?.data.subcategories ?? [];
      if (subs.isNotEmpty) {
        _subcategoriesCache[categoryId] = subs;
      }
    } catch (_) {}

    if (mounted) {
      setState(() {
        _isLoadingSubcategories = false;
      });
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<_SubGroupItem> _buildSubgroupsForCategory({
    required String categoryName,
    String? categoryId,
    required String searchQuery,
  }) {
    final List<_SubGroupItem> groups = [];

    if (categoryId != null && _subcategoriesCache.containsKey(categoryId)) {
      final subs = _subcategoriesCache[categoryId]!;
      for (final sub in subs) {
        final chips = <_ChipItem>[];
        if (sub.contents.isNotEmpty) {
          for (final content in sub.contents) {
            if (searchQuery.isEmpty ||
                content.name.toLowerCase().contains(searchQuery) ||
                sub.name.toLowerCase().contains(searchQuery) ||
                categoryName.toLowerCase().contains(searchQuery)) {
              chips.add(
                _ChipItem(
                  label: content.name,
                  subcategoryName: sub.name,
                  subcategoryId: sub.id,
                  contentName: content.name,
                  contentId: content.id,
                ),
              );
            }
          }
        } else {
          if (searchQuery.isEmpty ||
              sub.name.toLowerCase().contains(searchQuery) ||
              categoryName.toLowerCase().contains(searchQuery)) {
            chips.add(
              _ChipItem(
                label: sub.name,
                subcategoryName: sub.name,
                subcategoryId: sub.id,
              ),
            );
          }
        }

        if (chips.isNotEmpty) {
          groups.add(
            _SubGroupItem(
              subcategoryName: sub.name,
              subcategoryId: sub.id,
              chips: chips,
            ),
          );
        }
      }
    }

    if (groups.isEmpty) {
      final fallbackList = _fallbackTaxonomy[categoryName] ??
          _fallbackTaxonomy.entries
              .firstWhere(
                (e) =>
                    e.key.toLowerCase().contains(categoryName.toLowerCase()) ||
                    categoryName.toLowerCase().contains(e.key.toLowerCase()),
                orElse: () => _fallbackTaxonomy.entries.first,
              )
              .value;

      final filtered = fallbackList
          .where(
            (item) =>
                searchQuery.isEmpty ||
                item.toLowerCase().contains(searchQuery) ||
                categoryName.toLowerCase().contains(searchQuery),
          )
          .map(
            (item) => _ChipItem(
              label: item,
              subcategoryName: item,
            ),
          )
          .toList();

      if (filtered.isNotEmpty) {
        groups.add(
          _SubGroupItem(
            subcategoryName: "$categoryName Subcategories",
            chips: filtered,
          ),
        );
      }
    }

    return groups;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF111827);
    final subTextColor =
        isDark ? const Color(0xFFA1A2AE) : const Color(0xFF6B7280);
    final hintColor =
        isDark ? const Color(0xFFA1A2AE) : const Color(0xFF9CA3AF);
    final surfaceColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final borderColor =
        isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE5E7EB);

    final dashVm = context.watch<DashboardViewmodel>();
    final List<CategoryListData> apiCategories =
        dashVm.fetchAlertCategoryResponse.data?.data.data ?? [];
    final searchQuery = _searchCtrl.text.trim().toLowerCase();

    final List<CategoryListData> displayApiCategories = searchQuery.isEmpty
        ? apiCategories
        : apiCategories.where((cat) {
            if (cat.name.toLowerCase().contains(searchQuery)) return true;
            final cachedSubs = _subcategoriesCache[cat.id] ?? [];
            return cachedSubs.any(
              (s) =>
                  s.name.toLowerCase().contains(searchQuery) ||
                  s.contents.any(
                    (c) => c.name.toLowerCase().contains(searchQuery),
                  ),
            );
          }).toList();

    final List<String> fallbackCategories = _fallbackTaxonomy.keys
        .where(
          (k) =>
              searchQuery.isEmpty ||
              k.toLowerCase().contains(searchQuery) ||
              (_fallbackTaxonomy[k] ?? []).any(
                (s) => s.toLowerCase().contains(searchQuery),
              ),
        )
        .toList();

    final bool usingApi = displayApiCategories.isNotEmpty;
    final int categoryCount =
        usingApi ? displayApiCategories.length : fallbackCategories.length;
    final int safeIndex = categoryCount == 0
        ? 0
        : _activeCategoryIndex.clamp(0, categoryCount - 1);

    final String activeCategoryName = categoryCount == 0
        ? _selectedCategoryName
        : (usingApi
            ? displayApiCategories[safeIndex].name
            : fallbackCategories[safeIndex]);
    final String? activeCategoryId =
        usingApi && categoryCount > 0 ? displayApiCategories[safeIndex].id : null;

    final groups = _buildSubgroupsForCategory(
      categoryName: activeCategoryName,
      categoryId: activeCategoryId,
      searchQuery: searchQuery,
    );

    return GiftPoseBaseScaffold(
      includeHorizontalPadding: true,
      includeVerticalPadding: false,
      showAppBar: false,
      builder: (size) {
        return SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const YMargin(16),
              // App Bar
              Row(
                children: [
                  InkWell(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      Navigator.pop(context);
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      width: 40,
                      height: 40,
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
                      "Edit Category".tr(context),
                      textAlign: TextAlign.center,
                      style: GiftPoseTextStyle.normal(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: textColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 40),
                ],
              ),
              const YMargin(16),

              // Search Bar
              Container(
                height: 48,
                decoration: BoxDecoration(
                  color: surfaceColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: borderColor,
                    width: 1,
                  ),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    Icon(
                      Icons.search,
                      size: 20,
                      color: hintColor,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _searchCtrl,
                        style: GiftPoseTextStyle.normal(
                          fontSize: 14,
                          color: textColor,
                        ),
                        onChanged: (val) {
                          setState(() {
                            _activeCategoryIndex = 0;
                          });
                        },
                        decoration: InputDecoration(
                          hintText: "Search for category".tr(context),
                          hintStyle: GiftPoseTextStyle.normal(
                            fontSize: 14,
                            color: hintColor,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                    if (_searchCtrl.text.isNotEmpty)
                      GestureDetector(
                        onTap: () {
                          _searchCtrl.clear();
                          setState(() {});
                        },
                        child: Icon(
                          Icons.close,
                          size: 18,
                          color: hintColor,
                        ),
                      ),
                  ],
                ),
              ),
              const YMargin(16),

              // Selected Category & Subcategory Pills
              Text(
                "Selected Category".tr(context),
                style: GiftPoseTextStyle.normal(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: isDark ? Colors.white : const Color(0xFF374151),
                ),
              ),
              const YMargin(8),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (_selectedCategoryName.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF24B550).withOpacity(0.18)
                            : const Color(0xFFDCFCE7),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFF24B550),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _selectedCategoryName,
                            style: GiftPoseTextStyle.normal(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: isDark
                                  ? const Color(0xFF4ADE80)
                                  : const Color(0xFF16A34A),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (_selectedSubcategoryName.isNotEmpty &&
                      _selectedSubcategoryName.toLowerCase() !=
                          _selectedCategoryName.toLowerCase())
                    GestureDetector(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        setState(() {
                          _selectedSubcategoryName = "";
                          _selectedSubcategoryId = null;
                          _selectedContentName = null;
                          _selectedContentId = null;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF24B550).withOpacity(0.18)
                              : const Color(0xFFDCFCE7),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: const Color(0xFF24B550),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _selectedSubcategoryName,
                              style: GiftPoseTextStyle.normal(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: isDark
                                    ? const Color(0xFF4ADE80)
                                    : const Color(0xFF16A34A),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Icon(
                              Icons.close,
                              size: 14,
                              color: isDark
                                  ? const Color(0xFF4ADE80)
                                  : const Color(0xFF16A34A),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              const YMargin(16),

              // Two Column Body
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Left Column: Categories List
                    SizedBox(
                      width: 118,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                "Categories".tr(context),
                                style: GiftPoseTextStyle.normal(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: textColor,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                width: 1,
                                height: 14,
                                color: borderColor,
                              ),
                            ],
                          ),
                          const YMargin(12),
                          Expanded(
                            child: ListView.separated(
                              physics: const BouncingScrollPhysics(),
                              itemCount: categoryCount,
                              separatorBuilder: (_, __) => const YMargin(14),
                              itemBuilder: (context, index) {
                                final isSelected = safeIndex == index;
                                final catName = usingApi
                                    ? displayApiCategories[index].name
                                    : fallbackCategories[index];
                                final catId = usingApi
                                    ? displayApiCategories[index].id
                                    : null;

                                return InkWell(
                                  onTap: () {
                                    HapticFeedback.selectionClick();
                                    setState(() {
                                      _activeCategoryIndex = index;
                                      _selectedCategoryName = catName;
                                      _selectedCategoryId = catId;
                                    });
                                    if (catId != null) {
                                      _loadSubcategoriesFor(catId);
                                    }
                                  },
                                  borderRadius: BorderRadius.circular(6),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 2,
                                    ),
                                    child: Row(
                                      children: [
                                        // Active green vertical bar
                                        Container(
                                          width: 3.5,
                                          height: 22,
                                          decoration: BoxDecoration(
                                            color: isSelected
                                                ? const Color(0xFF24B550)
                                                : Colors.transparent,
                                            borderRadius:
                                                BorderRadius.circular(2),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            catName,
                                            style: GiftPoseTextStyle.normal(
                                              fontSize: 13,
                                              fontWeight: isSelected
                                                  ? FontWeight.w600
                                                  : FontWeight.w400,
                                              color: isSelected
                                                  ? (isDark
                                                      ? const Color(0xFF24B550)
                                                      : const Color(0xFF111827))
                                                  : subTextColor,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Divider
                    Container(
                      width: 1,
                      color: borderColor,
                      margin: const EdgeInsets.symmetric(horizontal: 10),
                    ),

                    // Right Column: Subcategories & Chips
                    Expanded(
                      child: _isLoadingSubcategories && groups.isEmpty
                          ? const Center(
                              child: SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Color(0xFF24B550),
                                  ),
                                ),
                              ),
                            )
                          : ListView.builder(
                              physics: const BouncingScrollPhysics(),
                              itemCount: groups.length,
                              itemBuilder: (context, index) {
                                final group = groups[index];
                                final isSubHeaderSelected =
                                    _selectedSubcategoryName.toLowerCase() ==
                                        group.subcategoryName.toLowerCase();

                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 16),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if (group.subcategoryName.isNotEmpty) ...[
                                        GestureDetector(
                                          onTap: () {
                                            HapticFeedback.selectionClick();
                                            setState(() {
                                              _selectedCategoryName =
                                                  activeCategoryName;
                                              _selectedCategoryId =
                                                  activeCategoryId;
                                              _selectedSubcategoryName =
                                                  group.subcategoryName;
                                              _selectedSubcategoryId =
                                                  group.subcategoryId;
                                              _selectedContentName = null;
                                              _selectedContentId = null;
                                            });
                                          },
                                          child: Text(
                                            group.subcategoryName,
                                            style: GiftPoseTextStyle.normal(
                                              fontSize: 12,
                                              fontWeight: isSubHeaderSelected
                                                  ? FontWeight.w600
                                                  : FontWeight.w500,
                                              color: isSubHeaderSelected
                                                  ? const Color(0xFF24B550)
                                                  : subTextColor,
                                            ),
                                          ),
                                        ),
                                        const YMargin(8),
                                      ],
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: group.chips.map((chip) {
                                          final isChipSelected =
                                              _selectedSubcategoryName
                                                      .toLowerCase()
                                                      .contains(
                                                        chip.label
                                                            .toLowerCase(),
                                                      ) ||
                                                  (_selectedContentName !=
                                                          null &&
                                                      _selectedContentName!
                                                              .toLowerCase() ==
                                                          chip.label
                                                              .toLowerCase());

                                          return GestureDetector(
                                            onTap: () {
                                              HapticFeedback.selectionClick();
                                              setState(() {
                                                _selectedCategoryName =
                                                    activeCategoryName;
                                                _selectedCategoryId =
                                                    activeCategoryId;
                                                _selectedSubcategoryId =
                                                    chip.subcategoryId;
                                                _selectedContentName =
                                                    chip.contentName;
                                                _selectedContentId =
                                                    chip.contentId;

                                                if (chip.contentName != null &&
                                                    chip.contentName!
                                                            .toLowerCase() !=
                                                        chip.subcategoryName
                                                            .toLowerCase()) {
                                                  _selectedSubcategoryName =
                                                      "${chip.subcategoryName} • ${chip.contentName}";
                                                } else {
                                                  _selectedSubcategoryName =
                                                      chip.label;
                                                }
                                              });
                                            },
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 14,
                                                vertical: 7,
                                              ),
                                              decoration: BoxDecoration(
                                                color: isChipSelected
                                                    ? (isDark
                                                        ? const Color(
                                                                0xFF24B550)
                                                            .withOpacity(0.18)
                                                        : const Color(
                                                            0xFFDCFCE7))
                                                    : surfaceColor,
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                                border: Border.all(
                                                  color: isChipSelected
                                                      ? const Color(0xFF24B550)
                                                      : borderColor,
                                                  width: 1,
                                                ),
                                              ),
                                              child: Text(
                                                chip.label,
                                                style:
                                                    GiftPoseTextStyle.normal(
                                                  fontSize: 12,
                                                  fontWeight: isChipSelected
                                                      ? FontWeight.w600
                                                      : FontWeight.w400,
                                                  color: isChipSelected
                                                      ? (isDark
                                                          ? const Color(
                                                              0xFF4ADE80)
                                                          : const Color(
                                                              0xFF16A34A))
                                                      : textColor,
                                                ),
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),

              const YMargin(12),
              // Submit Button
              GiftPoseButton(
                title: "Submit".tr(context),
                onTap: () {
                  HapticFeedback.heavyImpact();
                  final resolvedSub = _selectedSubcategoryName.trim().isNotEmpty
                      ? _selectedSubcategoryName.trim()
                      : (groups.isNotEmpty && groups.first.chips.isNotEmpty
                          ? groups.first.chips.first.label
                          : _selectedCategoryName);

                  if (widget.onCategorySelected != null) {
                    widget.onCategorySelected!(_selectedCategoryName);
                  } else {
                    final vm = context.read<RequesterViewModel>();
                    vm.setCategory(
                      name: _selectedCategoryName,
                      categoryId: _selectedCategoryId,
                      subcategoryName: resolvedSub,
                      subcategoryId: _selectedSubcategoryId,
                      contentName: _selectedContentName,
                      contentId: _selectedContentId,
                    );
                  }

                  Navigator.pop(context, {
                    'categoryName': _selectedCategoryName,
                    'categoryId': _selectedCategoryId,
                    'subcategoryName': resolvedSub,
                    'subcategoryId': _selectedSubcategoryId,
                    'contentName': _selectedContentName,
                    'contentId': _selectedContentId,
                  });
                },
              ),
              const YMargin(16),
            ],
          ),
        );
      },
    );
  }
}
