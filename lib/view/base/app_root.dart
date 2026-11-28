import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:flash_light_pro/controller/flash_light_controller.dart';
import 'package:flash_light_pro/controller/localization_controller.dart';
import 'package:flash_light_pro/core/config/admob/admob_config.dart';
import 'package:flash_light_pro/helper/localization/app_localizations.dart';
import 'package:flash_light_pro/helper/localization/messages.dart';
import 'package:flash_light_pro/helper/route_helper.dart';
import 'package:flash_light_pro/theme/dark_theme.dart';
import 'package:flash_light_pro/view/base/monetization_host.dart';

/// The app shell shared by `main.dart` and the test-facing [FlashLightPro].
///
/// Dependencies must already be registered by `GetDi`; this widget only binds
/// the localization controller to `GetMaterialApp` and owns navigation.
class AppRoot extends StatelessWidget {
  const AppRoot({super.key, required this.languages, this.monetization});

  final Map<String, Map<String, String>> languages;
  final AdConfig? monetization;

  @override
  Widget build(BuildContext context) {
    return MonetizationHost(
      config: monetization,
      child: GetBuilder<LocalizationController>(
        builder: (localization) {
          return GetMaterialApp(
            navigatorKey: Get.key,
            debugShowCheckedModeBanner: false,
            theme: buildDarkTheme(),
            locale: localization.locale,
            supportedLocales: localization.supportedLocales,
            localizationsDelegates: localization.delegates,
            translations: Messages(languages: languages),
            fallbackLocale: const Locale('en'),
            initialRoute: RouteHelper.getInitialRoute(),
            getPages: RouteHelper.routes,
            defaultTransition: Transition.topLevel,
            onGenerateTitle: (context) => AppLocalizations.of(context).appName,
            builder: (context, child) {
              return Obx(() {
                final reduceAnimations =
                    Get.find<FlashLightController>().reduceAnimationsRx.value;
                final media = MediaQuery.of(context);
                return MediaQuery(
                  data: reduceAnimations
                      ? media.copyWith(disableAnimations: true)
                      : media,
                  child: child ?? const SizedBox.shrink(),
                );
              });
            },
          );
        },
      ),
    );
  }
}
