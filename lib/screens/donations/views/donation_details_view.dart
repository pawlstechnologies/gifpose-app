import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:giftpose/screens/donations/models/donation_item.dart';
import 'package:giftpose/screens/donations/views/edit_post_view.dart';
import 'package:giftpose/screens/requester_flow/viewmodels/requester_viewmodel.dart';
import 'package:giftpose/utils/localization_provider.dart';
import 'package:giftpose/utils/theme/giftpose_text_style.dart';
import 'package:giftpose/utils/widgets/Giftpose_basescafold.dart';
import 'package:giftpose/utils/widgets/giftpose_button.dart';
import 'package:giftpose/utils/widgets/spacing.dart';

class DonationDetailsView extends StatelessWidget {
  final DonationItem item;

  const DonationDetailsView({
    super.key,
    required this.item,
  });

  void _showDeleteDialog(BuildContext context) {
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
          "Are you sure you want to delete this donation post? This action cannot be undone."
              .tr(context),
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
              if (context.mounted) {
                Navigator.pop(context);
              }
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
    final surfaceColor =
        isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF9FAFB);
    final borderColor =
        isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE5E7EB);

    return Consumer<RequesterViewModel>(
      builder: (context, vm, child) {
        // Retrieve fresh state from VM if updated
        final currentItem = vm.donations.firstWhere(
          (d) => d.id == item.id,
          orElse: () => item,
        );

        final displayImg = currentItem.imageUrls.isNotEmpty
            ? currentItem.imageUrls.first
            : currentItem.thumbnail;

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
                          "Item Details".tr(context),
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
                          // Hero Image Card
                          ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              width: double.infinity,
                              height: 260,
                              color: isDark
                                  ? const Color(0xFF1E1E1E)
                                  : const Color(0xFFE5E7EB),
                              child: displayImg.isNotEmpty
                                  ? Image.network(
                                      displayImg,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => const Icon(
                                        Icons.image_outlined,
                                        size: 60,
                                        color: Color(0xFF9CA3AF),
                                      ),
                                    )
                                  : const Icon(
                                      Icons.image_outlined,
                                      size: 60,
                                      color: Color(0xFF9CA3AF),
                                    ),
                            ),
                          ),
                          const YMargin(18),

                          // Title Row with Interested Users Link
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  currentItem.name,
                                  style: GiftPoseTextStyle.large(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: textColor,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                "Interested Users (${currentItem.interestedCount})"
                                    .tr(context),
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF24B550),
                                  decoration: TextDecoration.underline,
                                  decorationColor: Color(0xFF24B550),
                                ),
                              ),
                            ],
                          ),
                          const YMargin(6),

                          // Location Row
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on_outlined,
                                size: 16,
                                color: Color(0xFF24B550),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                currentItem.displayLocation,
                                style: GiftPoseTextStyle.normal(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w400,
                                  color: subTextColor,
                                ),
                              ),
                            ],
                          ),
                          const YMargin(18),

                          // Description Paragraph
                          Text(
                            currentItem.description.isNotEmpty
                                ? currentItem.description
                                : "No description provided.",
                            style: GiftPoseTextStyle.normal(
                              fontSize: 13,
                              fontWeight: FontWeight.w400,
                              color: subTextColor,
                            ).copyWith(height: 1.5),
                          ),
                          const YMargin(22),

                          // Mode of Pickup Card
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: surfaceColor,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: borderColor,
                                width: 1,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Mode of Pickup".tr(context),
                                  style: GiftPoseTextStyle.normal(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: textColor,
                                  ),
                                ),
                                const YMargin(12),
                                Row(
                                  children: [
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: isDark
                                            ? const Color(0xFF24B550)
                                                .withOpacity(0.18)
                                            : const Color(0xFFE8F8EE),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.location_on,
                                        size: 20,
                                        color: Color(0xFF24B550),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            currentItem.pickup.isNotEmpty
                                                ? currentItem.pickup
                                                : "Pick-up",
                                            style: GiftPoseTextStyle.normal(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                              color: textColor,
                                            ),
                                          ),
                                          const YMargin(2),
                                          Text(
                                            "Agree on a public meeting point"
                                                .tr(context),
                                            style: GiftPoseTextStyle.normal(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w400,
                                              color: subTextColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          const YMargin(32),

                          // Edit Post Button
                          GiftPoseButton(
                            title: "Edit Post".tr(context),
                            onTap: () {
                              HapticFeedback.heavyImpact();
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      EditPostView(item: currentItem),
                                ),
                              );
                            },
                          ),
                          const YMargin(12),

                          // Delete Post Button
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: OutlinedButton(
                              onPressed: () {
                                HapticFeedback.lightImpact();
                                _showDeleteDialog(context);
                              },
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(
                                  color: borderColor,
                                  width: 1,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                "Delete Post".tr(context),
                                style: GiftPoseTextStyle.normal(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: textColor,
                                ),
                              ),
                            ),
                          ),

                          const YMargin(24),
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
}
