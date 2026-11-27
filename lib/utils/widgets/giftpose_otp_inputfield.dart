import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class GiftPoseOtpInputField extends StatefulWidget {
  final int length;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onCompleted;

  const GiftPoseOtpInputField({
    super.key,
    this.length = 5,
    this.controller,
    this.onChanged,
    this.onCompleted,
  });

  @override
  State<GiftPoseOtpInputField> createState() => _GiftPoseOtpInputFieldState();
}

class _GiftPoseOtpInputFieldState extends State<GiftPoseOtpInputField> {
  late TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController();
    _controller.addListener(_handleTextChange);
  }

  void _handleTextChange() {
    setState(() {});
    widget.onChanged?.call(_controller.text);
    if (_controller.text.length == widget.length) {
      widget.onCompleted?.call(_controller.text);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_handleTextChange);
    if (widget.controller == null) {
      _controller.dispose();
    }
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currentText = _controller.text;
    final hasFocus = _focusNode.hasFocus;

    return GestureDetector(
      onTap: () {
        if (!_focusNode.hasFocus) {
          _focusNode.requestFocus();
        }
      },
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Hidden TextField
          Opacity(
            opacity: 0.0,
            child: SizedBox(
              width: double.infinity,
              height: 64.h,
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(widget.length),
                ],
                autofocus: true,
                showCursor: false,
              ),
            ),
          ),

          // 5 Individual Boxes matching iPhone 16 Pro - 37.png
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(widget.length, (index) {
              final isFilled = index < currentText.length;
              final isFocused = hasFocus &&
                  (index == currentText.length ||
                      (index == widget.length - 1 &&
                          currentText.length == widget.length));

              final char = isFilled ? currentText[index] : '';

              Color borderColor;
              double borderWidth;

              if (isFocused) {
                borderColor = isDark ? Colors.white : Colors.black;
                borderWidth = 1.4;
              } else if (isFilled) {
                borderColor = isDark ? Colors.white70 : const Color(0xFF1F2937);
                borderWidth = 1.2;
              } else {
                borderColor = isDark
                    ? const Color(0xFF374151)
                    : const Color(0xFFE5E7EB);
                borderWidth = 1.2;
              }

              return Container(
                width: 58.w,
                height: 64.h,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(
                    color: borderColor,
                    width: borderWidth,
                  ),
                ),
                child: Text(
                  char,
                  style: TextStyle(
                    fontFamily: 'Urbanist',
                    fontSize: 24.sp,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : const Color(0xFF111827),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}