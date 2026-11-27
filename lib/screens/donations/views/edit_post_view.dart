import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:giftpose/screens/donations/models/donation_item.dart';
import 'package:giftpose/screens/requester_flow/viewmodels/requester_viewmodel.dart';
import 'package:giftpose/screens/requester_flow/views/edit_category_view.dart';
import 'package:giftpose/screens/requester_flow/views/edit_location_view.dart';
import 'package:giftpose/utils/localization_provider.dart';
import 'package:giftpose/utils/theme/giftpose_text_style.dart';
import 'package:giftpose/utils/widgets/Giftpose_basescafold.dart';
import 'package:giftpose/utils/widgets/giftpose_button.dart';
import 'package:giftpose/utils/widgets/spacing.dart';

class EditPostView extends StatefulWidget {
  final DonationItem item;

  const EditPostView({
    super.key,
    required this.item,
  });

  @override
  State<EditPostView> createState() => _EditPostViewState();
}

class _EditPostViewState extends State<EditPostView> {
  late TextEditingController _nameCtrl;
  late TextEditingController _descCtrl;
  late String _selectedCategory;
  late String _location;
  late String _selectedPickupOption;
  final List<String> _images = [];
  bool _showSavedToast = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.item.name);
    _descCtrl = TextEditingController(text: widget.item.description);
    _selectedCategory = widget.item.categoryName.isNotEmpty
        ? widget.item.categoryName
        : "Electronics";
    _location = widget.item.displayLocation;
    _selectedPickupOption = widget.item.pickup.isNotEmpty
        ? widget.item.pickup
        : "Pickup";
    if (widget.item.imageUrls.isNotEmpty) {
      _images.addAll(widget.item.imageUrls);
    } else if (widget.item.thumbnail.isNotEmpty) {
      _images.add(widget.item.thumbnail);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _onSave() async {
    setState(() {
      _isSaving = true;
    });

    final vm = context.read<RequesterViewModel>();
    await vm.updateDonation(
      itemId: widget.item.id,
      name: _nameCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      category: _selectedCategory,
      location: _location,
      pickup: _selectedPickupOption,
    );

    setState(() {
      _isSaving = false;
      _showSavedToast = true;
    });

    HapticFeedback.heavyImpact();

    // Auto-dismiss toast after 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _showSavedToast = false;
        });
      }
    });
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

    return GiftPoseBaseScaffold(
      includeHorizontalPadding: true,
      includeVerticalPadding: false,
      showAppBar: false,
      builder: (size) {
        return SafeArea(
          child: Stack(
            children: [
              Column(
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
                          "Edit Post".tr(context),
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
                          // Images Horizontal Row with (X) and (+)
                          SizedBox(
                            height: 110,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: _images.length + 1,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: 14),
                              itemBuilder: (context, index) {
                                if (index == _images.length) {
                                  // (+) Add button
                                  return Center(
                                    child: InkWell(
                                      onTap: () {
                                        HapticFeedback.lightImpact();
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

                                final img = _images[index];
                                return Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(14),
                                      child: Container(
                                        width: 110,
                                        height: 110,
                                        color: surfaceColor,
                                        child: Image.network(
                                          img,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) => Icon(
                                            Icons.image_outlined,
                                            size: 40,
                                            color: hintColor,
                                          ),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      top: 6,
                                      right: 6,
                                      child: GestureDetector(
                                        onTap: () {
                                          HapticFeedback.lightImpact();
                                          setState(() {
                                            _images.removeAt(index);
                                          });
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
                          const YMargin(20),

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
                              controller: _nameCtrl,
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
                              controller: _descCtrl,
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
                            onTap: () async {
                              HapticFeedback.lightImpact();
                              final selected = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => EditCategoryView(
                                    currentCategory: _selectedCategory,
                                  ),
                                ),
                              );
                              if (selected is Map<String, dynamic>) {
                                setState(() {
                                  _selectedCategory =
                                      selected['categoryName']?.toString() ??
                                          _selectedCategory;
                                });
                              } else if (selected is String &&
                                  selected.isNotEmpty) {
                                setState(() {
                                  _selectedCategory = selected;
                                });
                              }
                            },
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
                                      Text(
                                        _selectedCategory,
                                        style: GiftPoseTextStyle.normal(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w400,
                                          color: textColor,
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
                                          _location,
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
                              InkWell(
                                onTap: () async {
                                  HapticFeedback.lightImpact();
                                  final loc = await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => EditLocationView(
                                        currentLocation: _location,
                                      ),
                                    ),
                                  );
                                  if (loc is String && loc.isNotEmpty) {
                                    setState(() {
                                      _location = loc;
                                    });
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

                          // Option 1 & 2 Row
                          Row(
                            children: [
                              _buildRadioOption("Pickup", isDark),
                              const SizedBox(width: 24),
                              _buildRadioOption("Personal Delivery", isDark),
                            ],
                          ),
                          const YMargin(14),

                          // Option 3
                          _buildRadioOption(
                            "Delivery Agent  (payment upon delivery)",
                            isDark,
                          ),

                          const YMargin(36),

                          // Save Changes Button
                          GiftPoseButton(
                            title: _isSaving
                                ? "Saving...".tr(context)
                                : "Save Changes".tr(context),
                            onTap: _onSave,
                          ),
                          const YMargin(24),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              // Floating Toast Notification matching iPhone 16 Pro - 160.png
              if (_showSavedToast)
                Positioned(
                  top: 10,
                  left: 12,
                  right: 12,
                  child: Material(
                    elevation: 6,
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: surfaceColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: borderColor,
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 22,
                            height: 22,
                            decoration: const BoxDecoration(
                              color: Color(0xFF24B550),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check,
                              size: 15,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              "Changes saved".tr(context),
                              style: GiftPoseTextStyle.normal(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: textColor,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _showSavedToast = false;
                              });
                            },
                            child: Icon(
                              Icons.close,
                              size: 18,
                              color: textColor,
                            ),
                          ),
                        ],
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

  Widget _buildRadioOption(String label, bool isDark) {
    final isSelected =
        _selectedPickupOption.toLowerCase().trim() == label.toLowerCase().trim();

    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() {
          _selectedPickupOption = label;
        });
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected
                    ? const Color(0xFF24B550)
                    : (isDark
                        ? const Color(0xFFA1A2AE)
                        : const Color(0xFF6B7280)),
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
          Text(
            label,
            style: GiftPoseTextStyle.normal(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: isDark ? Colors.white : const Color(0xFF374151),
            ),
          ),
        ],
      ),
    );
  }
}
