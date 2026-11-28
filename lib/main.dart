import 'dart:async';

import 'package:flash_light_pro/controller/ad_mobs_controller.dart';
import 'package:flash_light_pro/core/config/admob/admob_config.dart';
import 'package:flash_light_pro/data/repository/background_torch_service.dart';
import 'package:flash_light_pro/data/repository/shake_monitor_service.dart';
import 'package:flash_light_pro/helper/get_di.dart' as di;
import 'package:flash_light_pro/view/base/app_root.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final languages = await di.init(
    backgroundTorchService: MethodChannelBackgroundTorchService(),
    shakeMonitorService: MethodChannelShakeMonitorService(),
  );

  // Start the ad SDK during bootstrap so the first banner or app-open request
  // does not race initialization. Requests themselves stay gated by consent.
  unawaited(Get.find<AdMobsController>().initialize());

  runApp(MyApp(languages: languages, monetization: AdConfig.fromEnvironment()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.languages, this.monetization});

  final Map<String, Map<String, String>> languages;
  final AdConfig? monetization;

  @override
  Widget build(BuildContext context) {
    return AppRoot(languages: languages, monetization: monetization);
  }
}