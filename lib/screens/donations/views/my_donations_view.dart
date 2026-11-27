import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:giftpose/screens/donations/models/donation_item.dart';
import 'package:giftpose/screens/donations/views/donation_details_view.dart';
import 'package:giftpose/screens/donations/views/edit_post_view.dart';
import 'package:giftpose/screens/requester_flow/viewmodels/requester_viewmodel.dart';
import 'package:giftpose/utils/localization_provider.dart';
import 'package:giftpose/utils/theme/giftpose_text_style.dart';
import 'package:giftpose/utils/widgets/Giftpose_basescafold.dart';
import 'package:giftpose/utils/widgets/spacing.dart';

class MyDonationsView extends StatefulWidget {
  const MyDonationsView({super.key});

  @override
  State<MyDonationsView> createState() => _MyDonationsViewState();
}

class _MyDonationsViewState extends State<MyDonationsView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RequesterViewModel>().fetchMyDonations();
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
            color: isDark ? Colors.white : const Color(0xFF111827),
          ),
        ),
        content: Text(
          "Are you sure you want to delete '${item.name}'?".tr(context),
          style: GiftPoseTextStyle.normal(
            fontSize: 14,
            color: isDark ? const Color(0xFFA1A2AE) : const Color(0xFF6B7280),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              "Cancel".tr(context),
              style: TextStyle(
                color:
                    isDark ? const Color(0xFFA1A2AE) : const Color(0xFF6B7280),
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              final vm = context.read<RequesterViewModel>();
              await vm.deleteDonation(item.id);
            },
            child: Text(
              "Delete".tr(context),
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF111827);
    final subTextColor =
        isDark ? const Color(0xFFA1A2AE) : const Color(0xFF6B7280);
    final dividerColor =
        isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF3F4F6);

    return Consumer<RequesterViewModel>(
      builder: (context, vm, child) {
        final items = vm.filteredDonations;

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
                          "My Donations".tr(context),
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
                  const YMargin(18),

                  // Filter Pills Row
                  Row(
                    children: [
                      _buildFilterPill(
                        context,
                        title: "All",
                        isSelected: vm.activeFilter == "All",
                        isDark: isDark,
                        onTap: () => vm.setActiveFilter("All"),
                      ),
                      const SizedBox(width: 10),
                      _buildFilterPill(
                        context,
                        title: "Live",
                        isSelected: vm.activeFilter == "Live",
                        isDark: isDark,
                        onTap: () => vm.setActiveFilter("Live"),
                      ),
                      const SizedBox(width: 10),
                      _buildFilterPill(
                        context,
                        title: "Accepted",
                        isSelected: vm.activeFilter == "Accepted",
                        isDark: isDark,
                        onTap: () => vm.setActiveFilter("Accepted"),
                      ),
                    ],
                  ),
                  const YMargin(18),

                  // Items List
                  Expanded(
                    child: vm.isLoadingDonations
                        ? const Center(
                            child: CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Color(0xFF24B550),
                              ),
                            ),
                          )
                        : items.isEmpty
                            ? Center(
                                child: Text(
                                  "No donations found".tr(context),
                                  style: GiftPoseTextStyle.normal(
                                    fontSize: 14,
                                    color: subTextColor,
                                  ),
                                ),
                              )
                            : ListView.separated(
                                physics: const BouncingScrollPhysics(),
                                itemCount: items.length,
                                separatorBuilder: (_, __) => Divider(
                                  color: dividerColor,
                                  thickness: 1,
                                  height: 24,
                                ),
                                itemBuilder: (context, index) {
                                  final item = items[index];
                                  final displayImg =
                                      item.imageUrls.isNotEmpty
                                          ? item.imageUrls.first
                                          : item.thumbnail;

                                  return InkWell(
                                    onTap: () {
                                      HapticFeedback.lightImpact();
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              DonationDetailsView(item: item),
                                        ),
                                      );
                                    },
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        // Thumbnail
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          child: Container(
                                            width: 72,
                                            height: 72,
                                            color: isDark
                                                ? const Color(0xFF1E1E1E)
                                                : const Color(0xFFE5E7EB),
                                            child: displayImg.isNotEmpty
                                                ? Image.network(
                                                    displayImg,
                                                    fit: BoxFit.cover,
                                                    errorBuilder:
                                                        (_, __, ___) =>
                                                            const Icon(
                                                      Icons.image_outlined,
                                                      size: 32,
                                                      color: Color(0xFF9CA3AF),
                                                    ),
                                                  )
                                                : const Icon(
                                                    Icons.image_outlined,
                                                    size: 32,
                                                    color: Color(0xFF9CA3AF),
                                                  ),
                                          ),
                                        ),
                                        const SizedBox(width: 14),

                                        // Item info
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                item.name,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: GiftPoseTextStyle.normal(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w600,
                                                  color: textColor,
                                                ),
                                              ),
                                              const YMargin(5),
                                              Row(
                                                children: [
                                                  const Icon(
                                                    Icons.location_on_outlined,
                                                    size: 15,
                                                    color: Color(0xFF24B550),
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Expanded(
                                                    child: Text(
                                                      item.displayLocation,
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: GiftPoseTextStyle
                                                          .normal(
                                                        fontSize: 12,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                        color: subTextColor,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const YMargin(8),

                                              // Status Badge
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 10,
                                                  vertical: 4,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: item.isActive
                                                      ? (isDark
                                                          ? const Color(
                                                                  0xFF24B550)
                                                              .withOpacity(0.18)
                                                          : const Color(
                                                              0xFFE8F8EE))
                                                      : (isDark
                                                          ? const Color(
                                                              0xFF1E1E1E)
                                                          : const Color(
                                                              0xFFEFF0F3)),
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: Text(
                                                  item.displayStatus
                                                      .tr(context),
                                                  style:
                                                      GiftPoseTextStyle.normal(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w500,
                                                    color: item.isActive
                                                        ? const Color(
                                                            0xFF24B550)
                                                        : subTextColor,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),

                                        // Action Icons (Only on Active items)
                                        if (item.isActive)
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              // Edit Pencil
                                              IconButton(
                                                icon: Icon(
                                                  Icons.edit_outlined,
                                                  size: 19,
                                                  color: subTextColor,
                                                ),
                                                padding: EdgeInsets.zero,
                                                constraints:
                                                    const BoxConstraints(),
                                                onPressed: () {
                                                  HapticFeedback.lightImpact();
                                                  Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder: (context) =>
                                                          EditPostView(
                                                              item: item),
                                                    ),
                                                  );
                                                },
                                              ),
                                              const SizedBox(width: 14),

                                              // Delete Trash
                                              IconButton(
                                                icon: Icon(
                                                  Icons.delete_outline,
                                                  size: 19,
                                                  color: subTextColor,
                                                ),
                                                padding: EdgeInsets.zero,
                                                constraints:
                                                    const BoxConstraints(),
                                                onPressed: () {
                                                  HapticFeedback.lightImpact();
                                                  _showDeleteDialog(
                                                    context,
                                                    item,
                                                  );
                                                },
                                              ),
                                            ],
                                          ),
                                      ],
                                    ),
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

  Widget _buildFilterPill(
    BuildContext context, {
    required String title,
    required bool isSelected,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? const Color(0xFF24B550) : const Color(0xFF111827))
              : (isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF3F4F6)),
          borderRadius: BorderRadius.circular(20),
          border: isDark && !isSelected
              ? Border.all(color: const Color(0xFF2A2A2A), width: 1)
              : null,
        ),
        child: Text(
          title.tr(context),
          style: GiftPoseTextStyle.normal(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            color: isSelected
                ? Colors.white
                : (isDark ? const Color(0xFFA1A2AE) : const Color(0xFF4B5563)),
          ),
        ),
      ),
    );
  }
}
