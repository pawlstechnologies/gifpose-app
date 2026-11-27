import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:giftpose/screens/donations/models/donation_item.dart';
import 'package:giftpose/screens/donations/views/donation_details_view.dart';
import 'package:giftpose/screens/donations/views/edit_post_view.dart';
import 'package:giftpose/screens/main_view/viewmodels/dashboard_viewmodel.dart';
import 'package:giftpose/screens/requester_flow/viewmodels/requester_viewmodel.dart';
import 'package:giftpose/utils/localization_provider.dart';
import 'package:giftpose/utils/string_util_method.dart';
import 'package:giftpose/utils/theme/giftpose_text_style.dart';
import 'package:giftpose/utils/widgets/Giftpose_basescafold.dart';
import 'package:giftpose/utils/widgets/spacing.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  int _selectedTabIndex = 0; // 0: My Gifts, 1: My Requests, 2: Reviews

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RequesterViewModel>().fetchProfileData();
    });
  }

  void _showDeleteDialog(BuildContext context, DonationItem item) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          "Delete Post".tr(context),
          style: GiftPoseTextStyle.large(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: isDark ? const Color(0xFFF8FAFC) : const Color(0xFF1C2230),
          ),
        ),
        content: Text(
          "${'Are you sure you want to delete'.tr(context)} \"${item.name}\"?",
          style: GiftPoseTextStyle.medium(
            fontSize: 14,
            color: isDark ? const Color(0xFFA1A2AE) : const Color(0xFF7B8393),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              "Cancel".tr(context),
              style: GiftPoseTextStyle.medium(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color:
                    isDark ? const Color(0xFFA1A2AE) : const Color(0xFF7B8393),
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              await context
                  .read<RequesterViewModel>()
                  .deleteDonation(item.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("Item deleted".tr(context)),
                    backgroundColor: const Color(0xFF24B550),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
            child: Text(
              "Delete".tr(context),
              style: GiftPoseTextStyle.medium(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: const Color(0xFFE53935),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF050505) : Colors.white;
    final textColor =
        isDark ? Colors.white : const Color(0xFF1C2230);
    final subTextColor =
        isDark ? const Color(0xFFA1A2AE) : const Color(0xFF6B7280);
    final dividerColor =
        isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE8ECF2);

    return GiftPoseBaseScaffold(
      showAppBar: false,
      includeVerticalPadding: false,
      includeHorizontalPadding: false,
      backgroundColor: bgColor,
      builder: (size) {
        return Consumer2<RequesterViewModel, DashboardViewmodel>(
          builder: (context, requesterVm, dashboardVm, child) {
            final userObj = dashboardVm.currentUser?.user;
            final fullName = (userObj?.fullname.trim().isNotEmpty ?? false)
                ? userObj!.fullname.trim()
                : ((userObj?.username.trim().isNotEmpty ?? false)
                    ? userObj!.username.trim()
                    : "Sarah Jenkins");
            final locationText = requesterVm.profileLocation.trim().isNotEmpty
                ? requesterVm.profileLocation.trim()
                : "United Kingdom";
            final giftsGiven = requesterVm.giftsGivenCount;
            final donationsCount = requesterVm.donationsCount;

            return SafeArea(
              bottom: false,
              child: Column(
                children: [
                  const YMargin(4),
                  // Top App Bar (Back button only, "You" removed)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            HapticFeedback.lightImpact();
                            Navigator.of(context).pop();
                          },
                          child: Container(
                            width: 36,
                            height: 36,
                            alignment: Alignment.centerLeft,
                            color: Colors.transparent,
                            child: Icon(
                              Icons.chevron_left,
                              size: 28,
                              color: textColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        children: [
                          const YMargin(8),
                          // Profile Avatar with User Initials + Premium Verified Badge
                          Center(
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Container(
                                  width: 88,
                                  height: 88,
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? const Color(0xFF1E1E1E)
                                        : const Color(0xFFE5ECF9),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: const Color(0xFF24B550),
                                      width: 2,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    getInitials(fullName),
                                    style: TextStyle(
                                      fontFamily: 'Urbanist',
                                      fontSize: 28,
                                      fontWeight: FontWeight.w600,
                                      color: isDark
                                          ? Colors.white
                                          : const Color(0xFF24B550),
                                    ),
                                  ),
                                ),
                                if (dashboardVm.isSubscribed)
                                  Positioned(
                                    bottom: 2,
                                    right: 2,
                                    child: Container(
                                      width: 24,
                                      height: 24,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF24B550),
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: bgColor,
                                          width: 2,
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.verified,
                                        color: Colors.white,
                                        size: 13,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        const YMargin(10),
                        // Full Name
                        Text(
                          fullName,
                          style: GiftPoseTextStyle.large(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
                        ),
                        const YMargin(4),
                        // Location Row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              size: 14,
                              color: Color(0xFF24B550),
                            ),
                            const XMargin(4),
                            Text(
                              locationText,
                              style: GiftPoseTextStyle.small(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w400,
                                color: subTextColor,
                              ),
                            ),
                          ],
                        ),
                        const YMargin(18),

                        // Stats Cards Row ("Gifts Given" & "Donations")
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Row(
                            children: [
                              // Left Card: Gifts Given
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                    horizontal: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? const Color(0xFF1E1E1E)
                                        : const Color(0xFFFFFAF3),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: isDark
                                          ? const Color(0xFF2A2A2A)
                                          : const Color(0xFFFBE5C8),
                                      width: 1,
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      const Icon(
                                        Icons.card_giftcard_rounded,
                                        color: Color(0xFFE67E22),
                                        size: 20,
                                      ),
                                      const YMargin(6),
                                      Text(
                                        "$giftsGiven",
                                        style: GiftPoseTextStyle.large(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                          color: textColor,
                                        ),
                                      ),
                                      const YMargin(2),
                                      Text(
                                        "Gifts Given".tr(context),
                                        style: GiftPoseTextStyle.small(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w400,
                                          color: subTextColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const XMargin(14),
                              // Right Card: Donations
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                    horizontal: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? const Color(0xFF1E1E1E)
                                        : const Color(0xFFF2FDF6),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: isDark
                                          ? const Color(0xFF2A2A2A)
                                          : const Color(0xFFCCF5DC),
                                      width: 1,
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      const Icon(
                                        Icons.volunteer_activism_outlined,
                                        color: Color(0xFF24B550),
                                        size: 20,
                                      ),
                                      const YMargin(6),
                                      Text(
                                        "$donationsCount",
                                        style: GiftPoseTextStyle.large(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                          color: textColor,
                                        ),
                                      ),
                                      const YMargin(2),
                                      Text(
                                        "Donations".tr(context),
                                        style: GiftPoseTextStyle.small(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w400,
                                          color: subTextColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const YMargin(22),

                        // 3 Tabs: My Gifts | My Requests | Reviews
                        Container(
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: dividerColor,
                                width: 1,
                              ),
                            ),
                          ),
                          child: Row(
                            children: [
                              _buildTabItem(
                                context: context,
                                index: 0,
                                label: "My Gifts".tr(context),
                                textColor: textColor,
                                subTextColor: subTextColor,
                              ),
                              _buildTabItem(
                                context: context,
                                index: 1,
                                label: "My Requests".tr(context),
                                textColor: textColor,
                                subTextColor: subTextColor,
                              ),
                              _buildTabItem(
                                context: context,
                                index: 2,
                                label: "Reviews".tr(context),
                                textColor: textColor,
                                subTextColor: subTextColor,
                              ),
                            ],
                          ),
                        ),

                        // Tab Content
                        if (requesterVm.isLoadingDonations)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 48),
                            child: Center(
                              child: CircularProgressIndicator(
                                color: Color(0xFF24B550),
                              ),
                            ),
                          )
                        else if (_selectedTabIndex == 0)
                          _buildMyGiftsTab(
                            context,
                            requesterVm,
                            textColor,
                            subTextColor,
                            dividerColor,
                          )
                        else if (_selectedTabIndex == 1)
                          _buildMyRequestsTab(
                            context,
                            requesterVm,
                            textColor,
                            subTextColor,
                            dividerColor,
                          )
                        else
                          _buildReviewsTab(
                            context,
                            requesterVm,
                            isDark,
                            textColor,
                            subTextColor,
                            dividerColor,
                          ),
                      ],
                    ),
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

  Widget _buildTabItem({
    required BuildContext context,
    required int index,
    required String label,
    required Color textColor,
    required Color subTextColor,
  }) {
    final isSelected = _selectedTabIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() {
            _selectedTabIndex = index;
          });
          if (index == 2) {
            context.read<RequesterViewModel>().fetchUserReviews();
          }
        },
        behavior: HitTestBehavior.opaque,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                label,
                style: GiftPoseTextStyle.medium(
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected ? textColor : subTextColor,
                ),
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 2.5,
              width: double.infinity,
              color: isSelected ? const Color(0xFF24B550) : Colors.transparent,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMyGiftsTab(
    BuildContext context,
    RequesterViewModel viewModel,
    Color textColor,
    Color subTextColor,
    Color dividerColor,
  ) {
    final items = viewModel.donations;
    final previewItems = items.take(5).toList();

    if (previewItems.isEmpty) {
      return _buildEmptyState(
        context: context,
        icon: Icons.card_giftcard_rounded,
        title: "No gifts posted yet".tr(context),
        subtitle:
            "Items you share with the community will appear here.".tr(context),
        textColor: textColor,
        subTextColor: subTextColor,
      );
    }

    return Column(
      children: [
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          itemCount: previewItems.length,
          separatorBuilder: (_, __) => Divider(
            height: 1,
            thickness: 1,
            color: dividerColor,
          ),
          itemBuilder: (context, index) {
            final item = previewItems[index];
            return _ProfileItemRow(
              item: item,
              badgeLabel: item.isCompleted
                  ? "Completed".tr(context)
                  : (item.isPending
                      ? "Pending".tr(context)
                      : "Active".tr(context)),
              badgeType: item.isCompleted
                  ? _BadgeType.completed
                  : (item.isPending ? _BadgeType.pending : _BadgeType.active),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => DonationDetailsView(item: item),
                  ),
                );
              },
              onEdit: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => EditPostView(item: item),
                  ),
                );
              },
              onDelete: () => _showDeleteDialog(context, item),
            );
          },
        ),
        const YMargin(8),
        GestureDetector(
          onTap: () {
            HapticFeedback.lightImpact();
            viewModel.setActiveFilter("All");
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const MyGiftsFullView(),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              "View All.....",
              style: GiftPoseTextStyle.medium(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF24B550),
              ),
            ),
          ),
        ),
        const YMargin(24),
      ],
    );
  }

  Widget _buildMyRequestsTab(
    BuildContext context,
    RequesterViewModel viewModel,
    Color textColor,
    Color subTextColor,
    Color dividerColor,
  ) {
    final items = viewModel.myRequests;
    final previewItems = items.take(5).toList();

    if (previewItems.isEmpty) {
      return _buildEmptyState(
        context: context,
        icon: Icons.volunteer_activism_outlined,
        title: "No requests yet".tr(context),
        subtitle:
            "Items you request or express interest in will appear here.".tr(context),
        textColor: textColor,
        subTextColor: subTextColor,
      );
    }

    return Column(
      children: [
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          itemCount: previewItems.length,
          separatorBuilder: (_, __) => Divider(
            height: 1,
            thickness: 1,
            color: dividerColor,
          ),
          itemBuilder: (context, index) {
            final item = previewItems[index];
            return _ProfileItemRow(
              item: item,
              badgeLabel: item.isCompleted
                  ? "Completed".tr(context)
                  : "Pending".tr(context),
              badgeType:
                  item.isCompleted ? _BadgeType.completed : _BadgeType.pending,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => DonationDetailsView(item: item),
                  ),
                );
              },
              onEdit: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => EditPostView(item: item),
                  ),
                );
              },
              onDelete: () => _showDeleteDialog(context, item),
            );
          },
        ),
        const YMargin(8),
        GestureDetector(
          onTap: () {
            HapticFeedback.lightImpact();
            viewModel.setRequestsFilter("All");
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const MyRequestsFullView(),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              "View All.....",
              style: GiftPoseTextStyle.medium(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF24B550),
              ),
            ),
          ),
        ),
        const YMargin(24),
      ],
    );
  }

  Widget _buildEmptyState({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required Color textColor,
    required Color subTextColor,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 44),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF1E1E1E)
                    : const Color(0xFFF2FDF6),
                shape: BoxShape.circle,
                border: Border.all(
                  color: isDark
                      ? const Color(0xFF2A2A2A)
                      : const Color(0xFFCCF5DC),
                  width: 1,
                ),
              ),
              child: Icon(
                icon,
                size: 24,
                color: const Color(0xFF24B550),
              ),
            ),
            const YMargin(14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: GiftPoseTextStyle.medium(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
            const YMargin(6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: GiftPoseTextStyle.small(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: subTextColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReviewsTab(
    BuildContext context,
    RequesterViewModel requesterVm,
    bool isDark,
    Color textColor,
    Color subTextColor,
    Color dividerColor,
  ) {
    final cardBg = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final cardBorder =
        isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE8ECF2);

    final totalReviews = requesterVm.reviewsTotal;
    final avgRating = requesterVm.reviewsAverage;
    final breakdownMap = requesterVm.reviewsBreakdown;
    final ratingBreakdown = [5, 4, 3, 2, 1].map((stars) {
      final count = breakdownMap["$stars"] ?? 0;
      final ratio =
          totalReviews > 0 ? (count / totalReviews).clamp(0.0, 1.0) : 0.0;
      return {'stars': stars, 'count': count, 'ratio': ratio};
    }).toList();

    final reviews = requesterVm.reviewItems;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Overall Rating Summary Box
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: cardBorder, width: 1),
            ),
            child: Row(
              children: [
                // Left score block
                Column(
                  children: [
                    Text(
                      avgRating.toStringAsFixed(1),
                      style: GiftPoseTextStyle.large(
                        fontSize: 30,
                        fontWeight: FontWeight.w600,
                        color: textColor,
                      ),
                    ),
                    const YMargin(4),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(5, (idx) {
                        return Icon(
                          Icons.star_rounded,
                          size: 15,
                          color: idx < avgRating.round()
                              ? const Color(0xFFF59E0B)
                              : (isDark
                                  ? const Color(0xFF475569)
                                  : const Color(0xFFD1D5DB)),
                        );
                      }),
                    ),
                    const YMargin(4),
                    Text(
                      "$totalReviews ${totalReviews == 1 ? 'review'.tr(context) : 'reviews'.tr(context)}",
                      style: GiftPoseTextStyle.small(
                        fontSize: 12,
                        color: subTextColor,
                      ),
                    ),
                  ],
                ),
                const XMargin(20),
                // Right breakdown bars
                Expanded(
                  child: Column(
                    children: ratingBreakdown.map((row) {
                      final stars = row['stars'] as int;
                      final count = row['count'] as int;
                      final ratio = row['ratio'] as double;
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2.5),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 12,
                              child: Text(
                                "$stars",
                                style: GiftPoseTextStyle.small(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: textColor,
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.star_rounded,
                              size: 12,
                              color: Color(0xFFF59E0B),
                            ),
                            const XMargin(8),
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: ratio,
                                  minHeight: 6,
                                  backgroundColor: isDark
                                      ? const Color(0xFF2A2A2A)
                                      : const Color(0xFFEFF1F5),
                                  valueColor:
                                      const AlwaysStoppedAnimation<Color>(
                                    Color(0xFF24B550),
                                  ),
                                ),
                              ),
                            ),
                            const XMargin(8),
                            SizedBox(
                              width: 28,
                              child: Text(
                                "$count",
                                textAlign: TextAlign.right,
                                style: GiftPoseTextStyle.small(
                                  fontSize: 11,
                                  color: subTextColor,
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
            ),
          ),

          const YMargin(20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Reviews".tr(context),
                style: GiftPoseTextStyle.normal(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
              Text(
                "($totalReviews)",
                style: GiftPoseTextStyle.small(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: subTextColor,
                ),
              ),
            ],
          ),
          const YMargin(12),

          if (requesterVm.isLoadingReviews && reviews.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(
                child: CircularProgressIndicator(
                  color: Color(0xFF24B550),
                  strokeWidth: 2,
                ),
              ),
            )
          else if (reviews.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: cardBorder, width: 1),
              ),
              child: Column(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF2A2A2A)
                          : const Color(0xFFFFFBEB),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.star_outline_rounded,
                      size: 24,
                      color: Color(0xFFF59E0B),
                    ),
                  ),
                  const YMargin(12),
                  Text(
                    "No reviews yet".tr(context),
                    style: GiftPoseTextStyle.medium(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                  ),
                  const YMargin(6),
                  Text(
                    "Reviews from community members will appear here once you give or receive gifts."
                        .tr(context),
                    textAlign: TextAlign.center,
                    style: GiftPoseTextStyle.small(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w400,
                      color: subTextColor,
                    ),
                  ),
                ],
              ),
            )
          else
            // Review Cards
            ...reviews.map((rev) {
              final reviewerName =
                  (rev['name'] ?? 'Community Member').toString();
              final avatarUrl = (rev['avatar'] ?? '').toString();
              final rating = (rev['rating'] as num?)?.toInt() ?? 5;
              final timeText = (rev['time'] ?? 'RECENTLY').toString();
              final commentText = (rev['comment'] ?? '').toString();

              return Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: cardBorder, width: 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF2A2A2A)
                                : const Color(0xFFE8F5E9),
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: avatarUrl.isNotEmpty
                              ? ClipOval(
                                  child: Image.network(
                                    avatarUrl,
                                    width: 40,
                                    height: 40,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => Text(
                                      getInitials(reviewerName),
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF24B550),
                                      ),
                                    ),
                                  ),
                                )
                              : Text(
                                  getInitials(reviewerName),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF24B550),
                                  ),
                                ),
                        ),
                        const XMargin(12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                reviewerName,
                                style: GiftPoseTextStyle.medium(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: textColor,
                                ),
                              ),
                              const YMargin(2),
                              Row(
                                children: List.generate(5, (idx) {
                                  return Icon(
                                    Icons.star_rounded,
                                    size: 14,
                                    color: idx < rating
                                        ? const Color(0xFFF59E0B)
                                        : (isDark
                                            ? const Color(0xFF475569)
                                            : const Color(0xFFD1D5DB)),
                                  );
                                }),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          timeText,
                          style: GiftPoseTextStyle.small(
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                            color: subTextColor,
                          ),
                        ),
                      ],
                    ),
                    const YMargin(10),
                    Text(
                      commentText,
                      style: GiftPoseTextStyle.small(
                        fontSize: 13,
                        color: subTextColor,
                      ),
                    ),
                  ],
                ),
              );
            }),
          const YMargin(16),
        ],
      ),
    );
  }
}

// ============================================================================
// Full "My Gifts" Screen (iPhone 16 Pro - 151.png: All | Pending | Completed)
// ============================================================================
class MyGiftsFullView extends StatelessWidget {
  const MyGiftsFullView({super.key});

  void _showDeleteDialog(BuildContext context, DonationItem item) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          "Delete Post".tr(context),
          style: GiftPoseTextStyle.large(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: isDark ? const Color(0xFFF8FAFC) : const Color(0xFF1C2230),
          ),
        ),
        content: Text(
          "${'Are you sure you want to delete'.tr(context)} \"${item.name}\"?",
          style: GiftPoseTextStyle.medium(
            fontSize: 14,
            color: isDark ? const Color(0xFFA1A2AE) : const Color(0xFF7B8393),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              "Cancel".tr(context),
              style: GiftPoseTextStyle.medium(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color:
                    isDark ? const Color(0xFFA1A2AE) : const Color(0xFF7B8393),
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              await context
                  .read<RequesterViewModel>()
                  .deleteDonation(item.id);
            },
            child: Text(
              "Delete".tr(context),
              style: GiftPoseTextStyle.medium(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: const Color(0xFFE53935),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF050505) : Colors.white;
    final textColor =
        isDark ? const Color(0xFFF8FAFC) : const Color(0xFF1C2230);
    final dividerColor =
        isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE8ECF2);

    return GiftPoseBaseScaffold(
      showAppBar: false,
      includeVerticalPadding: false,
      includeHorizontalPadding: false,
      backgroundColor: bgColor,
      builder: (size) {
        return Consumer<RequesterViewModel>(
          builder: (context, viewModel, child) {
            final items = viewModel.filteredDonations;
            return SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const YMargin(4),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.of(context).pop(),
                          child: Container(
                            width: 36,
                            height: 36,
                            alignment: Alignment.centerLeft,
                            color: Colors.transparent,
                            child: Icon(
                              Icons.chevron_left,
                              size: 28,
                              color: textColor,
                            ),
                          ),
                        ),
                        Text(
                          "My Gifts".tr(context),
                          style: GiftPoseTextStyle.large(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(width: 36),
                      ],
                    ),
                  ),
                  const YMargin(16),
                  // Filter Pills: All | Pending | Completed
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        _FilterPill(
                          label: "All".tr(context),
                          isSelected: viewModel.activeFilter == "All",
                          onTap: () => viewModel.setActiveFilter("All"),
                        ),
                        const XMargin(10),
                        _FilterPill(
                          label: "Pending".tr(context),
                          isSelected: viewModel.activeFilter == "Pending",
                          onTap: () => viewModel.setActiveFilter("Pending"),
                        ),
                        const XMargin(10),
                        _FilterPill(
                          label: "Completed".tr(context),
                          isSelected: viewModel.activeFilter == "Completed",
                          onTap: () => viewModel.setActiveFilter("Completed"),
                        ),
                      ],
                    ),
                  ),
                  const YMargin(12),
                  Expanded(
                    child: items.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 32),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.card_giftcard_rounded,
                                    size: 36,
                                    color: const Color(0xFF24B550),
                                  ),
                                  const YMargin(12),
                                  Text(
                                    "No gifts found".tr(context),
                                    style: GiftPoseTextStyle.medium(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: textColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 8,
                            ),
                            itemCount: items.length,
                            separatorBuilder: (_, __) => Divider(
                              height: 1,
                              thickness: 1,
                              color: dividerColor,
                            ),
                            itemBuilder: (context, index) {
                              final item = items[index];
                              return _ProfileItemRow(
                                item: item,
                                badgeLabel: item.isCompleted
                                    ? "Completed".tr(context)
                                    : "Pending".tr(context),
                                badgeType: item.isCompleted
                                    ? _BadgeType.completed
                                    : _BadgeType.pending,
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          DonationDetailsView(item: item),
                                    ),
                                  );
                                },
                                onEdit: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => EditPostView(item: item),
                                    ),
                                  );
                                },
                                onDelete: () =>
                                    _showDeleteDialog(context, item),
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

// ============================================================================
// Full "My Requests" Screen (iPhone 16 Pro - 149.png: All | Active | Completed)
// ============================================================================
class MyRequestsFullView extends StatelessWidget {
  const MyRequestsFullView({super.key});

  void _showDeleteDialog(BuildContext context, DonationItem item) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          "Delete Post".tr(context),
          style: GiftPoseTextStyle.large(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: isDark ? const Color(0xFFF8FAFC) : const Color(0xFF1C2230),
          ),
        ),
        content: Text(
          "${'Are you sure you want to delete'.tr(context)} \"${item.name}\"?",
          style: GiftPoseTextStyle.medium(
            fontSize: 14,
            color: isDark ? const Color(0xFFA1A2AE) : const Color(0xFF7B8393),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              "Cancel".tr(context),
              style: GiftPoseTextStyle.medium(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color:
                    isDark ? const Color(0xFFA1A2AE) : const Color(0xFF7B8393),
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              await context
                  .read<RequesterViewModel>()
                  .deleteDonation(item.id);
            },
            child: Text(
              "Delete".tr(context),
              style: GiftPoseTextStyle.medium(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: const Color(0xFFE53935),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF050505) : Colors.white;
    final textColor =
        isDark ? const Color(0xFFF8FAFC) : const Color(0xFF1C2230);
    final dividerColor =
        isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE8ECF2);

    return GiftPoseBaseScaffold(
      showAppBar: false,
      includeVerticalPadding: false,
      includeHorizontalPadding: false,
      backgroundColor: bgColor,
      builder: (size) {
        return Consumer<RequesterViewModel>(
          builder: (context, viewModel, child) {
            final items = viewModel.filteredRequests;
            return SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const YMargin(4),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.of(context).pop(),
                          child: Container(
                            width: 36,
                            height: 36,
                            alignment: Alignment.centerLeft,
                            color: Colors.transparent,
                            child: Icon(
                              Icons.chevron_left,
                              size: 28,
                              color: textColor,
                            ),
                          ),
                        ),
                        Text(
                          "My Requests".tr(context),
                          style: GiftPoseTextStyle.large(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(width: 36),
                      ],
                    ),
                  ),
                  const YMargin(16),
                  // Filter Pills: All | Active | Completed
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        _FilterPill(
                          label: "All".tr(context),
                          isSelected: viewModel.requestsFilter == "All",
                          onTap: () => viewModel.setRequestsFilter("All"),
                        ),
                        const XMargin(10),
                        _FilterPill(
                          label: "Active".tr(context),
                          isSelected: viewModel.requestsFilter == "Active",
                          onTap: () => viewModel.setRequestsFilter("Active"),
                        ),
                        const XMargin(10),
                        _FilterPill(
                          label: "Completed".tr(context),
                          isSelected: viewModel.requestsFilter == "Completed",
                          onTap: () => viewModel.setRequestsFilter("Completed"),
                        ),
                      ],
                    ),
                  ),
                  const YMargin(12),
                  Expanded(
                    child: items.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 32),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.volunteer_activism_outlined,
                                    size: 36,
                                    color: const Color(0xFF24B550),
                                  ),
                                  const YMargin(12),
                                  Text(
                                    "No requests found".tr(context),
                                    style: GiftPoseTextStyle.medium(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: textColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 8,
                            ),
                            itemCount: items.length,
                            separatorBuilder: (_, __) => Divider(
                              height: 1,
                              thickness: 1,
                              color: dividerColor,
                            ),
                            itemBuilder: (context, index) {
                              final item = items[index];
                              return _ProfileItemRow(
                                item: item,
                                badgeLabel: item.isCompleted
                                    ? "Completed".tr(context)
                                    : "Active".tr(context),
                                badgeType: item.isCompleted
                                    ? _BadgeType.completed
                                    : _BadgeType.active,
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          DonationDetailsView(item: item),
                                    ),
                                  );
                                },
                                onEdit: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => EditPostView(item: item),
                                    ),
                                  );
                                },
                                onDelete: () =>
                                    _showDeleteDialog(context, item),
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

// ============================================================================
// Shared Widgets
// ============================================================================
enum _BadgeType { active, pending, completed }

class _FilterPill extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 9),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF24B550)
              : (isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF4F6F9)),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Text(
          label,
          style: GiftPoseTextStyle.medium(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected
                ? Colors.white
                : (isDark ? const Color(0xFFA1A2AE) : const Color(0xFF5A6275)),
          ),
        ),
      ),
    );
  }
}

class _ProfileItemRow extends StatelessWidget {
  final DonationItem item;
  final String badgeLabel;
  final _BadgeType badgeType;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ProfileItemRow({
    required this.item,
    required this.badgeLabel,
    required this.badgeType,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor =
        isDark ? const Color(0xFFF8FAFC) : const Color(0xFF1C2230);
    final subTextColor =
        isDark ? const Color(0xFFA1A2AE) : const Color(0xFF7B8393);

    Color badgeBg;
    Color badgeFg;
    switch (badgeType) {
      case _BadgeType.active:
        badgeBg = isDark
            ? const Color(0xFF24B550).withOpacity(0.18)
            : const Color(0xFFE8F8EE);
        badgeFg = const Color(0xFF24B550);
        break;
      case _BadgeType.pending:
        badgeBg = isDark
            ? const Color(0xFFE68A00).withOpacity(0.18)
            : const Color(0xFFFFF0DB);
        badgeFg = const Color(0xFFE68A00);
        break;
      case _BadgeType.completed:
        badgeBg = isDark ? const Color(0xFF2A2A2A) : const Color(0xFFEFF0F3);
        badgeFg = isDark ? const Color(0xFFCBD5E1) : const Color(0xFF5A6275);
        break;
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Thumbnail
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                item.thumbnail.isNotEmpty
                    ? item.thumbnail
                    : (item.imageUrls.isNotEmpty ? item.imageUrls.first : ""),
                width: 72,
                height: 72,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF1E1E1E)
                        : const Color(0xFFF1F3F6),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.card_giftcard_outlined,
                    color: Color(0xFF9AA3B2),
                  ),
                ),
              ),
            ),
            const XMargin(14),

            // Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GiftPoseTextStyle.medium(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: textColor,
                    ),
                  ),
                  const YMargin(4),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 14,
                        color: Color(0xFF24B550),
                      ),
                      const XMargin(3),
                      Expanded(
                        child: Text(
                          item.displayLocation,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GiftPoseTextStyle.small(
                            fontSize: 12,
                            color: subTextColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const YMargin(6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: badgeBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      badgeLabel,
                      style: GiftPoseTextStyle.small(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: badgeFg,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Right Action Icons (Edit & Delete for non-completed items)
            if (!item.isCompleted)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: onEdit,
                    icon: Icon(
                      Icons.edit_outlined,
                      size: 19,
                      color: subTextColor,
                    ),
                    visualDensity: VisualDensity.compact,
                    tooltip: "Edit Post",
                  ),
                  IconButton(
                    onPressed: onDelete,
                    icon: Icon(
                      Icons.delete_outline,
                      size: 19,
                      color: subTextColor,
                    ),
                    visualDensity: VisualDensity.compact,
                    tooltip: "Delete Post",
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
