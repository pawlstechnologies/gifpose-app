import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:giftpose/utils/localization_provider.dart';
import 'package:giftpose/utils/router/app_routes.dart';
import 'package:giftpose/utils/theme/giftpose_colors.dart';
import 'package:giftpose/utils/theme/giftpose_text_style.dart';
import 'package:giftpose/utils/widgets/giftpose_button.dart';
import 'package:giftpose/utils/widgets/spacing.dart';

class ItemActionSuccessModal extends StatelessWidget {
  final String title;
  final String description;
  final String buttonText;
  final VoidCallback? onOkay;

  const ItemActionSuccessModal({
    super.key,
    required this.title,
    required this.description,
    this.buttonText = "Okay",
    this.onOkay,
  });

  static Future<void> show(
    BuildContext context, {
    required String title,
    required String description,
    String buttonText = "Okay",
    VoidCallback? onOkay,
  }) {
    HapticFeedback.heavyImpact();
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (ctx) => PopScope(
        canPop: false,
        child: ItemActionSuccessModal(
          title: title,
          description: description,
          buttonText: buttonText,
          onOkay: onOkay,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: isDark ? Colors.white24 : Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const YMargin(24),

          // Success Icon Container
          Container(
            height: 76,
            width: 76,
            decoration: BoxDecoration(
              color: const Color(0xFF39D11F).withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Icon(
                Icons.check_circle_rounded,
                size: 46,
                color: Color(0xFF39D11F),
              ),
            ),
          ),
          const YMargin(20),

          // Title
          Text(
            title.tr(context),
            textAlign: TextAlign.center,
            style: GiftPoseTextStyle.medium(
              fontWeight: FontWeight.w700,
              fontSize: 20,
              color: Theme.of(context).textTheme.bodyLarge?.color,
            ),
          ),
          const YMargin(10),

          // Description
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Text(
              description.tr(context),
              textAlign: TextAlign.center,
              style: GiftPoseTextStyle.small(
                color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                fontSize: 14,
              ),
            ),
          ),
          const YMargin(28),

          // Action Button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: GiftPoseButton(
              title: buttonText.tr(context),
              textColor: Theme.of(context).scaffoldBackgroundColor,
              backgroundColor: GiftPoseColors.primaryColor,
              onTap: () {
                HapticFeedback.heavyImpact();
                Navigator.pop(context);
                if (onOkay != null) {
                  onOkay!();
                } else {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    AppRoutes.dashboard,
                    (route) => false,
                  );
                }
              },
            ),
          ),
          const YMargin(12),
        ],
      ),
    );
  }
}
