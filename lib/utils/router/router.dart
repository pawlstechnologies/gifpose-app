import 'package:flutter/material.dart';
import 'package:giftpose/screens/main_view/views/settings_page/about_page.dart';
import 'package:giftpose/screens/authentication/view/create_account.dart';
import 'package:giftpose/screens/authentication/view/enter_otp.dart';
import 'package:giftpose/screens/authentication/view/forgot_password_view.dart';
import 'package:giftpose/screens/authentication/view/password_changed.dart';
import 'package:giftpose/screens/authentication/view/reset_password_view.dart';
import 'package:giftpose/screens/authentication/view/sigin_in_view.dart';
import 'package:giftpose/screens/authentication/view/verify_email.dart';
import 'package:giftpose/screens/main_view/views/settings_page/help_center.dart';
import 'package:giftpose/screens/main_view/views/settings_page/language_view.dart';
import 'package:giftpose/screens/main_view/views/settings_page/premium_page.dart';
import 'package:giftpose/screens/main_view/views/settings_page/delete_account_page.dart';
import 'package:giftpose/screens/main_view/views/settings_page/billing_history_page.dart';
import 'package:giftpose/utils/localization_provider.dart';


import 'package:giftpose/screens/main_view/views/dashboard_view.dart';
import 'package:giftpose/screens/main_view/views/notification_alert.dart';
import 'package:giftpose/screens/main_view/views/notification_view.dart';
import 'package:giftpose/screens/main_view/views/settings_view.dart';
import 'package:giftpose/screens/onboarding/views/consent_view.dart';
import 'package:giftpose/screens/onboarding/views/notification_interval_view.dart';
import 'package:giftpose/screens/onboarding/views/onboarding_view.dart';
import 'package:giftpose/screens/onboarding/views/splash_screen.dart';
import 'package:giftpose/screens/onboarding/views/postcode_view.dart';
import 'package:giftpose/screens/onboarding/views/terms_view.dart';
import 'package:giftpose/screens/main_view/views/search_results_view.dart';
import 'package:giftpose/screens/requester_flow/views/post_an_item.dart';
import 'package:giftpose/screens/requester_flow/views/edit_category_view.dart';
import 'package:giftpose/screens/requester_flow/views/edit_location_view.dart';
import 'package:giftpose/screens/requester_flow/views/post_success_view.dart';
import 'package:giftpose/screens/donations/views/my_donations_view.dart';
import 'package:giftpose/screens/donations/views/donation_details_view.dart';
import 'package:giftpose/screens/donations/views/edit_post_view.dart';
import 'package:giftpose/screens/donations/models/donation_item.dart';
import 'package:giftpose/screens/profile/views/profile_view.dart';
import 'package:giftpose/utils/router/app_routes.dart';



class Routers {
  static Route<dynamic> generateRoute(
      RouteSettings settings, BuildContext context) {
    Widget routeWidget;
    final args = settings.arguments;

    switch (settings.name) {
      case AppRoutes.splash:
        routeWidget = const SplashScreen();
        break;
      case AppRoutes.onboard:
        routeWidget = const WelcomeScreen();
        break;
      case AppRoutes.consentPage:
        routeWidget = const ConsentScreen();
        break;
      case AppRoutes.premiumSubscription:
        routeWidget = PremiumSubscriptionView();
        break;
      case AppRoutes.postcodePage:
        routeWidget = PostcodeScreen();
        break;
      case AppRoutes.notificationIntervalPage:
        routeWidget = const NotificationIntervalView();
        break;
            case AppRoutes.notificationsPage:
        routeWidget = NotificationView();
        break;
               case AppRoutes.notificationsAlert:
        routeWidget = NotificationAlert();
        break;
      case AppRoutes.settingsPage:
        routeWidget = SettingsView();
        break;
      case AppRoutes.deleteAccountPage:
        routeWidget = const DeleteAccountPage();
        break;
            case AppRoutes.dashboard:
        routeWidget =  DashboardView();
        break;
             case AppRoutes.createAccountPage:
        routeWidget = CreateAccountScreen();
        break;
             case AppRoutes.siginInPage:
        routeWidget = SigininScreen();
        break;

             case AppRoutes.verifyEmailScreen:
        routeWidget = VerifyEmailScreen();
        break;
             case AppRoutes.forgotPasswordScreen:
        routeWidget = ForgotPasswordScreen();
        break;
             case AppRoutes.passwordChanged:
        routeWidget = PasswordChangedScreen();
        break;
            case AppRoutes.resetPasswordScreen:
        routeWidget = ResetPasswordScreen();
        break;
            case AppRoutes.enterOtpScreen:
        routeWidget = EnterOtpScreen();
        break;
            case AppRoutes.languagePage:
        routeWidget = LanguageView();
        break;
                case AppRoutes.helpCenter:
        routeWidget = HelpCenter();
        break;
              case AppRoutes.billingHistory:
        routeWidget = const BillingHistoryPage();
        break;
      case AppRoutes.termsAndConduct:
        routeWidget = const TermsAndConductScreen();
        break;

      case AppRoutes.aboutPage:
        routeWidget = AboutPage();
        break;

      case AppRoutes.searchPage:
        routeWidget = SearchResultsView(
          initialQuery: args is String ? args : (args is Map ? (args['query'] ?? '') : ''),
        );
        break;

      case AppRoutes.postAnItem:
        routeWidget = const PostAnItemScreen();
        break;

      case AppRoutes.editCategory:
        routeWidget = EditCategoryView(
          currentCategory: args is String ? args : null,
        );
        break;

      case AppRoutes.editLocation:
        routeWidget = EditLocationView(
          currentLocation: args is String ? args : null,
        );
        break;

      case AppRoutes.postSuccess:
        if (args is Map) {
          routeWidget = PostSuccessView(
            itemName: args['itemName'] ?? 'Gift Item',
            location: args['location'] ?? 'United Kingdom',
            imageFile: args['imageFile'],
            imageUrl: args['imageUrl'],
          );
        } else {
          routeWidget = const PostSuccessView(
            itemName: 'Gift Item',
            location: 'United Kingdom',
          );
        }
        break;

      case AppRoutes.myDonations:
        routeWidget = const MyDonationsView();
        break;

      case AppRoutes.profileScreen:
        routeWidget = const ProfileView();
        break;

      case AppRoutes.donationDetails:
        if (args is DonationItem) {
          routeWidget = DonationDetailsView(item: args);
        } else {
          routeWidget = const MyDonationsView();
        }
        break;

      case AppRoutes.editPost:
        if (args is DonationItem) {
          routeWidget = EditPostView(item: args);
        } else {
          routeWidget = const MyDonationsView();
        }
        break;

      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'.tr(context)),
            ),
          ),
        );
    }

    return _createRoute(child: routeWidget, settings: settings);
  }

  static Route _createRoute({required Widget child, RouteSettings? settings}) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: animation,
          child: child,
        );
      },
    );
  }
}


