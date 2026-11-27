import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:giftpose/screens/requester_flow/viewmodels/requester_viewmodel.dart';
import 'package:giftpose/screens/requester_flow/views/edit_category_view.dart';
import 'package:giftpose/screens/requester_flow/views/edit_location_view.dart';
import 'package:giftpose/screens/requester_flow/views/post_success_view.dart';
import 'package:giftpose/utils/localization_provider.dart';
import 'package:giftpose/utils/theme/giftpose_colors.dart';
import 'package:giftpose/utils/theme/giftpose_text_style.dart';
import 'package:giftpose/utils/widgets/Giftpose_basescafold.dart';
import 'package:giftpose/utils/widgets/giftpose_button.dart';
import 'package:giftpose/utils/widgets/spacing.dart';

class PostAnItemScreen extends StatefulWidget {
  const PostAnItemScreen({super.key});

  @override
  State<PostAnItemScreen> createState() => _PostAnItemScreenState();
}

class _PostAnItemScreenState extends State<PostAnItemScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<RequesterViewModel>().initDefaultLocation(context);
      }
    });
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  void _onUploadTapped(RequesterViewModel vm) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(
                  Icons.photo_library_outlined,
                  color: Color(0xFF24B550),
                ),
                title: Text(
                  "Choose from Gallery".tr(context),
                  style: GiftPoseTextStyle.normal(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: isDark ? Colors.white : const Color(0xFF111827),
                  ),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  vm.pickImages(fromCamera: false).then((_) {
                    if (vm.selectedImages.isNotEmpty) {
                      vm.analyzeImages();
                    }
                  });
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.camera_alt_outlined,
                  color: Color(0xFF24B550),
                ),
                title: Text(
                  "Take a Photo".tr(context),
                  style: GiftPoseTextStyle.normal(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: isDark ? Colors.white : const Color(0xFF111827),
                  ),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  vm.pickImages(fromCamera: true).then((_) {
                    if (vm.selectedImages.isNotEmpty) {
                      vm.analyzeImages();
                    }
                  });
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShimmerBox({
    required double width,
    required double height,
    required bool isDark,
  }) {
    final baseColor =
        isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE5E7EB);
    final highlightColor =
        isDark ? const Color(0xFF3A3A3A) : const Color(0xFFF3F4F6);

    return AnimatedBuilder(
      animation: _shimmerController,
      builder: (context, child) {
        return Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(height / 2),
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [baseColor, highlightColor, baseColor],
              stops: [
                (_shimmerController.value - 0.3).clamp(0.0, 1.0),
                _shimmerController.value,
                (_shimmerController.value + 0.3).clamp(0.0, 1.0),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _openCategorySelector(RequesterViewModel vm) async {
    HapticFeedback.lightImpact();
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditCategoryView(
          currentCategory: vm.selectedCategory,
          currentSubcategory: vm.selectedSubcategory,
        ),
      ),
    );
    if (result is Map<String, dynamic>) {
      vm.setCategory(
        name: result['categoryName']?.toString() ?? vm.selectedCategory,
        categoryId: result['categoryId']?.toString(),
        subcategoryName: result['subcategoryName']?.toString(),
        subcategoryId: result['subcategoryId']?.toString(),
        contentName: result['contentName']?.toString(),
        contentId: result['contentId']?.toString(),
      );
    } else if (result is String && result.isNotEmpty) {
      vm.setCategory(name: result);
    }
  }

  Widget _buildRadioOption({
    required BuildContext context,
    required RequesterViewModel vm,
    required String label,
    required bool isDark,
  }) {
    final isSelected =
        vm.pickupOption.toLowerCase().trim() == label.toLowerCase().trim();
    final textColor = isDark ? Colors.white : const Color(0xFF374151);
    final inactiveBorder =
        isDark ? const Color(0xFFA1A2AE) : const Color(0xFF6B7280);

    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
        vm.setPickupOption(label);
      },
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? const Color(0xFF24B550) : inactiveBorder,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? Center(
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: Color(0xFF24B550),
                          shape: BoxShape.circle,
                        ),
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label.tr(context),
                style: GiftPoseTextStyle.normal(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: textColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF111827);
    final labelColor = isDark ? Colors.white : const Color(0xFF1F2937);
    final hintColor =
        isDark ? const Color(0xFFA1A2AE) : const Color(0xFF9CA3AF);
    final surfaceColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final pillBgColor =
        isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF3F4F6);
    final borderColor =
        isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE5E7EB);

    return Consumer<RequesterViewModel>(
      builder: (context, vm, child) {
        final hasImages = vm.selectedImages.isNotEmpty;
        final isAnalyzing = vm.isAnalyzing;
        final isReview = hasImages && !isAnalyzing;

        final appBarTitle = isReview
            ? "Review the Post".tr(context)
            : "Post an Item".tr(context);

        return GiftPoseBaseScaffold(
          includeHorizontalPadding: true,
          includeVerticalPadding: false,
          showAppBar: false,
          builder: (size) {
            return SafeArea(
              child: Column(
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
                          appBarTitle,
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

                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 1. Initial State Sparkle Banner
                          if (!hasImages) ...[
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? const Color(0xFF1E1E1E)
                                    : const Color(0xFFFEFBE8),
                                borderRadius: BorderRadius.circular(12),
                                border: isDark
                                    ? Border.all(
                                        color: const Color(0xFF2A2A2A),
                                        width: 1,
                                      )
                                    : null,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  const Text(
                                    "✨",
                                    style: TextStyle(fontSize: 18),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      "Upload an Image(s) and we will automatically fill in  details for you"
                                          .tr(context),
                                      style: GiftPoseTextStyle.normal(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w400,
                                        color: isDark
                                            ? Colors.white
                                            : const Color(0xFF374151),
                                      ).copyWith(height: 1.35),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const YMargin(20),

                            // Dotted upload box (iPhone 16 Pro - 49.png)
                            DottedBorder(
                              options: RoundedRectDottedBorderOptions(
                                color: GiftPoseColors.primaryColor,
                                strokeWidth: 1.5,
                                dashPattern: const [6, 4],
                                radius: const Radius.circular(16),
                              ),
                              child: InkWell(
                                onTap: () {
                                  HapticFeedback.lightImpact();
                                  _onUploadTapped(vm);
                                },
                                borderRadius: BorderRadius.circular(16),
                                child: Container(
                                  height: 156,
                                  width: double.infinity,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? const Color(0xFF1E1E1E)
                                            .withOpacity(0.5)
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.image_outlined,
                                        size: 32,
                                        color: textColor,
                                      ),
                                      const YMargin(10),
                                      Text(
                                        "Click here to upload your image"
                                            .tr(context),
                                        style: GiftPoseTextStyle.normal(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w500,
                                          color: textColor,
                                        ),
                                      ),
                                      const YMargin(4),
                                      Text(
                                        "Up to 10 Images supported".tr(context),
                                        style: GiftPoseTextStyle.normal(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w400,
                                          color: hintColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const YMargin(24),
                          ],

                          // 2. Analyzing & Review State Images Row (iPhone 16 Pro - 50 & 51.png)
                          if (hasImages) ...[
                            SizedBox(
                              height: 110,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: vm.selectedImages.length + 1,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(width: 14),
                                itemBuilder: (context, index) {
                                  if (index == vm.selectedImages.length) {
                                    // Circular (+) button
                                    return Center(
                                      child: InkWell(
                                        onTap: () {
                                          HapticFeedback.lightImpact();
                                          _onUploadTapped(vm);
                                        },
                                        borderRadius: BorderRadius.circular(24),
                                        child: Container(
                                          width: 44,
                                          height: 44,
                                          decoration: BoxDecoration(
                                            color: pillBgColor,
                                            shape: BoxShape.circle,
                                            border: isDark
                                                ? Border.all(
                                                    color: borderColor,
                                                    width: 1,
                                                  )
                                                : null,
                                          ),
                                          child: Icon(
                                            Icons.add,
                                            size: 24,
                                            color: textColor,
                                          ),
                                        ),
                                      ),
                                    );
                                  }

                                  final file = vm.selectedImages[index];
                                  return Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(14),
                                        child: Image.file(
                                          file,
                                          width: 110,
                                          height: 110,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                      if (!isAnalyzing)
                                        Positioned(
                                          top: 6,
                                          right: 6,
                                          child: GestureDetector(
                                            onTap: () {
                                              HapticFeedback.lightImpact();
                                              vm.removeImage(index);
                                            },
                                            child: Container(
                                              width: 22,
                                              height: 22,
                                              decoration: BoxDecoration(
                                                color: Colors.black
                                                    .withOpacity(0.75),
                                                shape: BoxShape.circle,
                                              ),
                                              child: const Icon(
                                                Icons.close,
                                                size: 14,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  );
                                },
                              ),
                            ),
                            const YMargin(18),
                          ],

                          // 3. Analyzing Banner (iPhone 16 Pro - 50.png)
                          if (isAnalyzing) ...[
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? const Color(0xFF24B550).withOpacity(0.15)
                                    : const Color(0xFFF0FDF4),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isDark
                                      ? const Color(0xFF24B550)
                                          .withOpacity(0.35)
                                      : const Color(0xFFDCFCE7),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Color(0xFF24B550),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    "Analyzing Image......".tr(context),
                                    style: GiftPoseTextStyle.normal(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: labelColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const YMargin(20),
                          ],

                          // Item Name Section
                          Text(
                            "Item Name".tr(context),
                            style: GiftPoseTextStyle.normal(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: labelColor,
                            ),
                          ),
                          const YMargin(8),

                          if (isAnalyzing)
                            Container(
                              height: 48,
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 14,
                              ),
                              decoration: BoxDecoration(
                                color: surfaceColor,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: borderColor,
                                  width: 1,
                                ),
                              ),
                              alignment: Alignment.centerLeft,
                              child: _buildShimmerBox(
                                width: size.width * 0.75,
                                height: 16,
                                isDark: isDark,
                              ),
                            )
                          else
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
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                              alignment: Alignment.centerLeft,
                              child: TextField(
                                controller: vm.nameController,
                                style: GiftPoseTextStyle.normal(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w400,
                                  color: textColor,
                                ),
                                decoration: InputDecoration(
                                  hintText: "Enter the item name".tr(context),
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

                          const YMargin(20),

                          // Item Description Section
                          Text(
                            "Item Description".tr(context),
                            style: GiftPoseTextStyle.normal(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: labelColor,
                            ),
                          ),
                          const YMargin(8),

                          if (isAnalyzing)
                            Container(
                              height: 140,
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: surfaceColor,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: borderColor,
                                  width: 1,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildShimmerBox(
                                    width: size.width * 0.7,
                                    height: 16,
                                    isDark: isDark,
                                  ),
                                  const YMargin(12),
                                  _buildShimmerBox(
                                    width: size.width * 0.55,
                                    height: 16,
                                    isDark: isDark,
                                  ),
                                  const YMargin(12),
                                  _buildShimmerBox(
                                    width: size.width * 0.65,
                                    height: 16,
                                    isDark: isDark,
                                  ),
                                ],
                              ),
                            )
                          else
                            Container(
                              height: 140,
                              decoration: BoxDecoration(
                                color: surfaceColor,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: borderColor,
                                  width: 1,
                                ),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              child: TextField(
                                controller: vm.descriptionController,
                                maxLines: 5,
                                style: GiftPoseTextStyle.normal(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w400,
                                  color: textColor,
                                ),
                                decoration: InputDecoration(
                                  hintText: "Describe your item".tr(context),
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

                          // Category, Subcategory, Pickup Location & Pickup-options
                          if (!isAnalyzing) ...[
                            const YMargin(22),

                            // Category Section
                            Text(
                              "Category".tr(context),
                              style: GiftPoseTextStyle.normal(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: labelColor,
                              ),
                            ),
                            const YMargin(8),

                            InkWell(
                              onTap: () => _openCategorySelector(vm),
                              borderRadius: BorderRadius.circular(8),
                              child: Column(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 6,
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            vm.selectedCategory,
                                            style: GiftPoseTextStyle.normal(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w400,
                                              color: textColor,
                                            ),
                                          ),
                                        ),
                                        Icon(
                                          Icons.chevron_right,
                                          size: 20,
                                          color: hintColor,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Divider(
                                    color: borderColor,
                                    thickness: 1,
                                    height: 12,
                                  ),
                                ],
                              ),
                            ),

                            const YMargin(16),

                            // Sub Category Section
                            Text(
                              "Sub Category".tr(context),
                              style: GiftPoseTextStyle.normal(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: labelColor,
                              ),
                            ),
                            const YMargin(8),

                            InkWell(
                              onTap: () => _openCategorySelector(vm),
                              borderRadius: BorderRadius.circular(8),
                              child: Column(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 6,
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            vm.selectedSubcategory.isNotEmpty
                                                ? vm.selectedSubcategory
                                                : vm.selectedCategory,
                                            style: GiftPoseTextStyle.normal(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w400,
                                              color: textColor,
                                            ),
                                          ),
                                        ),
                                        Icon(
                                          Icons.chevron_right,
                                          size: 20,
                                          color: hintColor,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Divider(
                                    color: borderColor,
                                    thickness: 1,
                                    height: 12,
                                  ),
                                ],
                              ),
                            ),

                            const YMargin(18),

                            // Pickup Location Section
                            Text(
                              "Pickup Location".tr(context),
                              style: GiftPoseTextStyle.normal(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: labelColor,
                              ),
                            ),
                            const YMargin(10),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                // Location Pill
                                Flexible(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: pillBgColor,
                                      borderRadius: BorderRadius.circular(20),
                                      border: isDark
                                          ? Border.all(
                                              color: borderColor,
                                              width: 1,
                                            )
                                          : null,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.location_on_outlined,
                                          size: 16,
                                          color: isDark
                                              ? const Color(0xFF24B550)
                                              : const Color(0xFF374151),
                                        ),
                                        const SizedBox(width: 6),
                                        Flexible(
                                          child: Text(
                                            vm.pickupLocation,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: GiftPoseTextStyle.normal(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w500,
                                              color: isDark
                                                  ? Colors.white
                                                  : const Color(0xFF374151),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                const SizedBox(width: 12),

                                // Edit Link
                                InkWell(
                                  onTap: () async {
                                    HapticFeedback.lightImpact();
                                    final loc = await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => EditLocationView(
                                          currentLocation: vm.pickupLocation,
                                        ),
                                      ),
                                    );
                                    if (loc is Map<String, dynamic>) {
                                      vm.setLocation(
                                        loc['location']?.toString() ??
                                            vm.pickupLocation,
                                        postcode: loc['postcode']?.toString(),
                                        lat: loc['lat'] as double?,
                                        lng: loc['lng'] as double?,
                                      );
                                    } else if (loc is String &&
                                        loc.trim().isNotEmpty) {
                                      vm.setLocation(
                                        loc.trim(),
                                        postcode: loc.trim(),
                                      );
                                    }
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 4,
                                      horizontal: 8,
                                    ),
                                    child: Text(
                                      "Edit".tr(context),
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: Color(0xFF24B550),
                                        decoration: TextDecoration.underline,
                                        decorationColor: Color(0xFF24B550),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const YMargin(22),

                            // Pickup-options Radio Section
                            Text(
                              "Pickup-options".tr(context),
                              style: GiftPoseTextStyle.normal(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: labelColor,
                              ),
                            ),
                            const YMargin(12),

                            Wrap(
                              spacing: 24,
                              runSpacing: 10,
                              children: [
                                _buildRadioOption(
                                  context: context,
                                  vm: vm,
                                  label: "Pickup",
                                  isDark: isDark,
                                ),
                                _buildRadioOption(
                                  context: context,
                                  vm: vm,
                                  label: "Personal Delivery",
                                  isDark: isDark,
                                ),
                              ],
                            ),
                            const YMargin(10),
                            _buildRadioOption(
                              context: context,
                              vm: vm,
                              label: "Delivery Agent  (payment upon delivery)",
                              isDark: isDark,
                            ),
                          ],

                          const YMargin(40),
                        ],
                      ),
                    ),
                  ),

                  // Bottom Action Buttons
                  if (!isAnalyzing) ...[
                    if (!hasImages)
                      GiftPoseButton(
                        title: "Post".tr(context),
                        onTap: () {
                          HapticFeedback.heavyImpact();
                          if (vm.selectedImages.isEmpty) {
                            _onUploadTapped(vm);
                          }
                        },
                      )
                    else if (isReview)
                      GiftPoseButton(
                        title: vm.isPosting
                            ? "Posting...".tr(context)
                            : "Confirm".tr(context),
                        onTap: () async {
                          if (vm.isPosting) return;
                          HapticFeedback.heavyImpact();
                          final success = await vm.confirmPost();
                          if (success && context.mounted) {
                            final imageFile = vm.selectedImages.isNotEmpty
                                ? vm.selectedImages.first
                                : null;
                            final name =
                                vm.nameController.text.trim().isNotEmpty
                                    ? vm.nameController.text.trim()
                                    : "Gift Item";
                            final loc = vm.pickupLocation;

                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => PostSuccessView(
                                  itemName: name,
                                  location: loc,
                                  imageFile: imageFile,
                                ),
                              ),
                            );
                          }
                        },
                      ),
                    const YMargin(16),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }
}
