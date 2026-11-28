import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:flash_light_pro/data/model/update_config.dart';
import 'package:flash_light_pro/view/screens/home/home_screen.dart';
import 'package:flash_light_pro/view/screens/screen_light/screen_light_page.dart';
import 'package:flash_light_pro/view/screens/settings/privacy_policy_page.dart';
import 'package:flash_light_pro/view/screens/settings/settings_page.dart';
import 'package:flash_light_pro/view/screens/settings/terms_and_conditions_page.dart';
import 'package:flash_light_pro/view/screens/updates/update_gate.dart';

/// Central route table. Pages are built only here and pushed by name through
/// [Get], so no layer needs to know a page type or hold a [BuildContext].
class RouteHelper {
  static const String initial = '/';
  static const String screenLight = '/screen-light';
  static const String settings = '/settings';
  static const String privacyPolicy = '/privacy-policy';
  static const String termsAndConditions = '/terms-and-conditions';
  static const String licenses = '/licenses';

  /// The initial page builder cannot read widget parameters, so the app shell
  /// hands the same configuration to the update gate here.
  static UpdateConfig updateConfig = const UpdateConfig();

  static String getInitialRoute() => initial;

  static final List<GetPage> routes = [
    GetPage(
      name: initial,
      page: () => UpdateGate(config: updateConfig, child: const HomeScreen()),
      transition: Transition.cupertinoDialog,
    ),
    GetPage(
      name: screenLight,
      page: () => const ScreenLightPage(),
      transition: Transition.native,
    ),
    GetPage(
      name: settings,
      page: () => const SettingsPage(),
      transition: Transition.native,
    ),
    GetPage(
      name: privacyPolicy,
      page: () => const PrivacyPolicyPage(),
      transition: Transition.native,
    ),
    GetPage(
      name: termsAndConditions,
      page: () => const TermsAndConditionsPage(),
      transition: Transition.native,
    ),
    GetPage(name: licenses, page: _licensesPage, transition: Transition.native),
  ];

  static Future<T?> toScreenLight<T>() => _push<T>(screenLight);

  static Future<T?> toSettings<T>() => _push<T>(settings);

  static Future<T?> toPrivacyPolicy<T>() => _push<T>(privacyPolicy);

  static Future<T?> toTerms<T>() => _push<T>(termsAndConditions);

  static Future<T?> toLicenses<T>({
    required String applicationName,
    required String applicationVersion,
  }) => _push<T>(
    licenses,
    arguments: (
      applicationName: applicationName,
      applicationVersion: applicationVersion,
    ),
  );

  static Future<T?> _push<T>(String name, {Object? arguments}) =>
      Get.toNamed<T>(name, arguments: arguments) ?? Future<T?>.value();

  static Widget _licensesPage() {
    final arguments = Get.arguments;
    if (arguments is ({String applicationName, String applicationVersion})) {
      return LicensePage(
        applicationName: arguments.applicationName,
        applicationVersion: arguments.applicationVersion,
      );
    }
    return const LicensePage();
  }
}
