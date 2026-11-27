import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:giftpose/gen/assets.gen.dart';
import 'package:giftpose/screens/authentication/viewmodel/authentication_viewmodel.dart';
import 'package:giftpose/utils/localization_provider.dart';
import 'package:giftpose/utils/router/app_routes.dart';
import 'package:giftpose/utils/theme/giftpose_colors.dart';
import 'package:giftpose/utils/validators.dart';
import 'package:giftpose/utils/widgets/Giftpose_basescafold.dart';
import 'package:giftpose/utils/widgets/giftpose_button.dart';
import 'package:giftpose/utils/widgets/giftpose_textfield.dart';
import 'package:giftpose/utils/widgets/giftpose_toast.dart';
import 'package:giftpose/utils/widgets/spacing.dart';
import 'package:provider/provider.dart';

class CreateAccountScreen extends StatefulWidget {
  const CreateAccountScreen({super.key});

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen>
    with Validators {
  final _formKey = GlobalKey<FormState>();
  bool _agreedToTerms = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryTextColor = isDark ? Colors.white : const Color(0xFF111827);
    final secondaryTextColor =
        isDark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280);
    final socialBgColor =
        isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF3F4F6);

    return Consumer<AuthenticationViewModel>(
      builder: (context, vm, child) {
        return GiftPoseBaseScaffold(
          showAppBar: false,
          hasGradient: false,
          includeHorizontalPadding: false,
          includeVerticalPadding: false,
          builder: (size) {
            return SafeArea(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      YMargin(16.h),

                      // Top Bar with Back Arrow
                      Row(
                        children: [
                          InkWell(
                            borderRadius: BorderRadius.circular(20.r),
                            onTap: () {
                              HapticFeedback.selectionClick();
                              if (Navigator.canPop(context)) {
                                Navigator.pop(context);
                              } else {
                                Navigator.pushReplacementNamed(
                                  context,
                                  AppRoutes.dashboard,
                                );
                              }
                            },
                            child: Padding(
                              padding: EdgeInsets.all(8.r),
                              child: Assets.icons.back.svg(
                                colorFilter: ColorFilter.mode(
                                  primaryTextColor,
                                  BlendMode.srcIn,
                                ),
                                width: 20.w,
                                height: 20.h,
                              ),
                            ),
                          ),
                          const Spacer(),
                        ],
                      ),

                      YMargin(12.h),

                      // Gift Logo
                      Assets.images.logo.image(
                        height: 52.h,
                        width: 52.w,
                        fit: BoxFit.contain,
                      ),

                      YMargin(20.h),

                      // Title
                      Text(
                        "Create an Account".tr(context),
                        style: TextStyle(
                          fontFamily: 'Urbanist',
                          fontSize: 24.sp,
                          fontWeight: FontWeight.w600,
                          color: primaryTextColor,
                        ),
                      ),

                      YMargin(28.h),

                      // Full Name
                      GiftPoseTextField(
                        controller: vm.fullNameCtrl,
                        hintText: "Enter your name".tr(context),
                        fieldName: "Full Name".tr(context),
                        validator: isRequired,
                      ),

                      YMargin(14.h),

                      // Email address
                      GiftPoseTextField(
                        controller: vm.emailCtrl,
                        hintText: "Enter your email address".tr(context),
                        fieldName: "Email address".tr(context),
                        validator: isValidEmailAddress,
                      ),

                      YMargin(14.h),

                      // Username
                      GiftPoseTextField(
                        controller: vm.usernameCtrl,
                        hintText: "Enter your username".tr(context),
                        fieldName: "Username".tr(context),
                        validator: isRequired,
                      ),

                      YMargin(14.h),

                      // Enter Password
                      GiftPoseTextField(
                        controller: vm.passwordCtrl,
                        hintText: "Enter your password".tr(context),
                        fieldName: "Enter Password".tr(context),
                        obscureText: vm.obscureText,
                        validator: validatePassword(
                          shouldContainSpecialChars: false,
                          shouldContainCapitalLetter: false,
                          shouldContainNumber: false,
                          minLength: 6,
                          maxLength: 32,
                          errorMessage: "Password must be at least 6 characters",
                        ),
                        suffixIcon: IconButton(
                          onPressed: () {
                            vm.updateObscureText();
                          },
                          icon: Icon(
                            vm.obscureText
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: Colors.grey,
                            size: 20.r,
                          ),
                        ),
                      ),

                      YMargin(14.h),

                      // Confirm Password
                      GiftPoseTextField(
                        controller: vm.confirmPasswordCtrl,
                        hintText: "Enter your password".tr(context),
                        fieldName: "Confirm Password".tr(context),
                        obscureText: vm.obscureText2,
                        validator: (value) {
                          if (vm.passwordCtrl.text != value) {
                            return "Passwords do not match".tr(context);
                          }
                          return null;
                        },
                        suffixIcon: IconButton(
                          onPressed: () {
                            vm.updateObscureText2();
                          },
                          icon: Icon(
                            vm.obscureText2
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: Colors.grey,
                            size: 20.r,
                          ),
                        ),
                      ),

                      YMargin(16.h),

                      // Terms and Condition Checkbox matching iPhone 16 Pro - 34.png
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          GestureDetector(
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() {
                                _agreedToTerms = !_agreedToTerms;
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              width: 20.r,
                              height: 20.r,
                              decoration: BoxDecoration(
                                color: _agreedToTerms
                                    ? GiftPoseColors.primaryColor
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(4.r),
                                border: Border.all(
                                  color: _agreedToTerms
                                      ? GiftPoseColors.primaryColor
                                      : (isDark
                                          ? const Color(0xFF4B5563)
                                          : const Color(0xFFD1D5DB)),
                                  width: 1.5,
                                ),
                              ),
                              child: _agreedToTerms
                                  ? Icon(
                                      Icons.check,
                                      size: 14.r,
                                      color: Colors.white,
                                    )
                                  : null,
                            ),
                          ),
                          XMargin(10.w),
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                style: TextStyle(
                                  fontFamily: 'Urbanist',
                                  fontSize: 13.5.sp,
                                  fontWeight: FontWeight.w400,
                                  color: secondaryTextColor,
                                ),
                                children: [
                                  TextSpan(
                                    text: "I agree to the ".tr(context),
                                  ),
                                  TextSpan(
                                    text: "Terms and condition".tr(context),
                                    style: TextStyle(
                                      color: GiftPoseColors.primaryColor,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    recognizer: TapGestureRecognizer()
                                      ..onTap = () {
                                        HapticFeedback.selectionClick();
                                        Navigator.pushNamed(
                                          context,
                                          AppRoutes.termsAndConduct,
                                        );
                                      },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),

                      YMargin(24.h),

                      // SignUp Button
                      GiftPoseButton(
                        title: "SignUp".tr(context),
                        height: 52.h,
                        borderRadius: 12.r,
                        fontSize: 16.sp,
                        backgroundColor: GiftPoseColors.primaryColor,
                        textColor: Colors.white,
                        isEnabled: _agreedToTerms,
                        onTap: () {
                          if (!_agreedToTerms) {
                            CustomToast.show(
                              context: context,
                              message:
                                  "Please agree to the Terms and condition"
                                      .tr(context),
                            );
                            return;
                          }
                          if (_formKey.currentState!.validate()) {
                            HapticFeedback.heavyImpact();
                            vm.createAccount();
                          }
                        },
                      ),

                      YMargin(28.h),

                      // Divider with "Or Sign Up with"
                      Row(
                        children: [
                          Expanded(
                            child: Divider(
                              color: isDark
                                  ? const Color(0xFF374151)
                                  : const Color(0xFFE5E7EB),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 14.w),
                            child: Text(
                              "Or Sign Up with".tr(context),
                              style: TextStyle(
                                fontFamily: 'Urbanist',
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w400,
                                color: secondaryTextColor,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Divider(
                              color: isDark
                                  ? const Color(0xFF374151)
                                  : const Color(0xFFE5E7EB),
                            ),
                          ),
                        ],
                      ),

                      YMargin(24.h),

                      // Social Buttons Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildSocialButton(
                            child: Assets.icons.ex.svg(
                              width: 18.w,
                              height: 18.h,
                              colorFilter: ColorFilter.mode(
                                primaryTextColor,
                                BlendMode.srcIn,
                              ),
                            ),
                            bgColor: socialBgColor,
                          ),
                          XMargin(16.w),
                          _buildSocialButton(
                            child: Assets.images.facebook.image(
                              width: 24.w,
                              height: 24.h,
                            ),
                            bgColor: socialBgColor,
                          ),
                          XMargin(16.w),
                          _buildSocialButton(
                            child: Assets.icons.apple.svg(
                              width: 20.w,
                              height: 20.h,
                              colorFilter: ColorFilter.mode(
                                primaryTextColor,
                                BlendMode.srcIn,
                              ),
                            ),
                            bgColor: socialBgColor,
                          ),
                          XMargin(16.w),
                          _buildSocialButton(
                            child: Assets.images.google.image(
                              width: 22.w,
                              height: 22.h,
                            ),
                            bgColor: socialBgColor,
                          ),
                        ],
                      ),

                      YMargin(32.h),

                      // Already have an Account? Login
                      InkWell(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          Navigator.pushReplacementNamed(
                            context,
                            AppRoutes.siginInPage,
                          );
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Already have an Account? ".tr(context),
                              style: TextStyle(
                                fontFamily: 'Urbanist',
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w400,
                                color: secondaryTextColor,
                              ),
                            ),
                            Text(
                              "Login".tr(context),
                              style: TextStyle(
                                fontFamily: 'Urbanist',
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                color: GiftPoseColors.primaryColor,
                              ),
                            ),
                          ],
                        ),
                      ),

                      YMargin(32.h),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSocialButton({
    required Widget child,
    required Color bgColor,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(26.r),
      onTap: () {
        HapticFeedback.selectionClick();
      },
      child: Container(
        width: 52.r,
        height: 52.r,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bgColor,
          shape: BoxShape.circle,
        ),
        child: child,
      ),
    );
  }
}
