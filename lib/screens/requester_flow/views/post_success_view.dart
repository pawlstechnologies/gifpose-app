import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:giftpose/screens/requester_flow/viewmodels/requester_viewmodel.dart';
import 'package:giftpose/utils/localization_provider.dart';
import 'package:giftpose/utils/router/app_routes.dart';
import 'package:giftpose/utils/theme/giftpose_text_style.dart';
import 'package:giftpose/utils/widgets/Giftpose_basescafold.dart';
import 'package:giftpose/utils/widgets/giftpose_button.dart';
import 'package:giftpose/utils/widgets/spacing.dart';

class PostSuccessView extends StatelessWidget {
  final String itemName;
  final String location;
  final File? imageFile;
  final String? imageUrl;

  const PostSuccessView({
    super.key,
    required this.itemName,
    required this.location,
    this.imageFile,
    this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF111827);
    final subTextColor =
        isDark ? const Color(0xFFA1A2AE) : const Color(0xFF6B7280);
    final borderColor =
        isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE5E7EB);

    return GiftPoseBaseScaffold(
      includeHorizontalPadding: true,
      includeVerticalPadding: false,
      showAppBar: false,
      builder: (size) {
        return SafeArea(
          child: Column(
            children: [
              const Spacer(flex: 2),

              // Title
              Text(
                "Item Posted Successfully".tr(context),
                textAlign: TextAlign.center,
                style: GiftPoseTextStyle.large(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
              const YMargin(10),

              // Subtitle
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  "Your $itemName is now live and  visible to people"
                      .tr(context),
                  textAlign: TextAlign.center,
                  style: GiftPoseTextStyle.normal(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: subTextColor,
                  ).copyWith(height: 1.4),
                ),
              ),
              const YMargin(28),

              // Mint Card with Thumbnail & Location
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF1E1E1E)
                      : const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark
                        ? const Color(0xFF24B550).withOpacity(0.35)
                        : const Color(0xFFDCFCE7),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    // Image thumbnail
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: 58,
                        height: 58,
                        color: isDark
                            ? const Color(0xFF2A2A2A)
                            : const Color(0xFFE5E7EB),
                        child: imageFile != null
                            ? Image.file(
                                imageFile!,
                                fit: BoxFit.cover,
                              )
                            : (imageUrl != null && imageUrl!.isNotEmpty)
                                ? Image.network(
                                    imageUrl!,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => const Icon(
                                      Icons.image,
                                      color: Color(0xFF9CA3AF),
                                    ),
                                  )
                                : const Icon(
                                    Icons.card_giftcard_outlined,
                                    size: 32,
                                    color: Color(0xFF9CA3AF),
                                  ),
                      ),
                    ),
                    const SizedBox(width: 14),

                    // Details
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            itemName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GiftPoseTextStyle.normal(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: textColor,
                            ),
                          ),
                          const YMargin(6),
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on_outlined,
                                size: 16,
                                color: Color(0xFF24B550),
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  location,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GiftPoseTextStyle.normal(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w400,
                                    color: subTextColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const YMargin(32),

              // View my Posting Button
              GiftPoseButton(
                title: "View my Posting".tr(context),
                onTap: () {
                  HapticFeedback.heavyImpact();
                  final vm = context.read<RequesterViewModel>();
                  vm.resetPostState();
                  vm.fetchMyDonations();
                  Navigator.pushReplacementNamed(
                    context,
                    AppRoutes.myDonations,
                  );
                },
              ),
              const YMargin(14),

              // Go back to home Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    context.read<RequesterViewModel>().resetPostState();
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      AppRoutes.dashboard,
                      (route) => false,
                    );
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
                    "Go back to home".tr(context),
                    style: GiftPoseTextStyle.normal(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                  ),
                ),
              ),

              const Spacer(flex: 3),
            ],
          ),
        );
      },
    );
  }
}
