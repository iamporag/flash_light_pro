import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import 'package:flash_light_pro/controller/flash_light_controller.dart';
import 'package:flash_light_pro/helper/localization/app_localizations.dart';
import 'package:flash_light_pro/helper/localization/app_translations.dart';

/// Owns the active [Locale] and exposes the translation maps to GetX.
///
/// The stored language is part of the flashlight settings, so this controller
/// mirrors that state instead of keeping a second copy of it.
class LocalizationController extends GetxController {
  LocalizationController(this._flashLight);

  final FlashLightController _flashLight;
  Worker? _localeWorker;

  Map<String, Map<String, String>> get languages => appTranslations;

  List<Locale> get supportedLocales => AppLocalizations.supportedLocales;

  List<LocalizationsDelegate<dynamic>> get delegates =>
      AppLocalizations.localizationsDelegates;

  Locale get locale => Locale(_flashLight.appLanguageRx.value.languageCode);

  @override
  void onInit() {
    super.onInit();
    Get.locale = locale;
    _localeWorker = ever(_flashLight.appLanguageRx, (language) {
      // GetMaterialApp prefers Get.locale over its own locale property.
      Get.locale = Locale(language.languageCode);
      update();
    });
  }

  @override
  void onClose() {
    _localeWorker?.dispose();
    super.onClose();
  }
}
