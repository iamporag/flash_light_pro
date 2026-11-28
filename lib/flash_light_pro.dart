import 'package:flash_light_pro/data/repository/device_controls.dart';
import 'package:flash_light_pro/data/repository/native_controls.dart';
import 'package:flash_light_pro/data/repository/background_torch_service.dart';
import 'package:flash_light_pro/data/repository/torch_service.dart';
import 'package:flash_light_pro/core/config/admob/admob_config.dart';
import 'package:flash_light_pro/data/repository/sequence_player.dart';
import 'package:flash_light_pro/data/repository/settings_repository.dart';
import 'package:flash_light_pro/data/repository/shake_monitor_service.dart';
import 'package:flash_light_pro/data/repository/shake_service.dart';
import 'package:flash_light_pro/data/api/store_launcher.dart';
import 'package:flash_light_pro/data/api/update_gateway.dart';
import 'package:flash_light_pro/data/repository/update_policy_store.dart';
import 'package:flash_light_pro/data/model/app_version.dart';
import 'package:flash_light_pro/data/model/update_config.dart';
import 'package:flash_light_pro/helper/get_di.dart';
import 'package:flash_light_pro/controller/localization_controller.dart';
import 'package:flash_light_pro/helper/route_helper.dart';
import 'package:flash_light_pro/view/base/app_root.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FlashLightPro extends StatefulWidget {
  const FlashLightPro({
    super.key,
    this.torchService,
    this.torchStateSource,
    this.backgroundTorchService,
    this.shakeService,
    this.shakeMonitorService,
    this.nativeControlsSource,
    this.deviceControls,
    this.settingsRepository,
    this.sequencePlayer,
    this.updateGateway,
    this.updatePolicyStore,
    this.storeLauncher,
    this.updateConfig = const UpdateConfig(),
    this.updateCurrentVersion,
    this.updateClock,
    this.monetization,
  });

  final TorchService? torchService;
  final TorchStateSource? torchStateSource;
  final BackgroundTorchService? backgroundTorchService;
  final ShakeService? shakeService;
  final ShakeMonitorService? shakeMonitorService;
  final NativeControlsSource? nativeControlsSource;
  final DeviceControls? deviceControls;
  final SettingsRepository? settingsRepository;
  final SequencePlayer? sequencePlayer;

  final UpdateGateway? updateGateway;
  final UpdatePolicyStore? updatePolicyStore;
  final StoreLauncher? storeLauncher;
  final UpdateConfig updateConfig;
  final AppVersion? updateCurrentVersion;
  final DateTime Function()? updateClock;

  /// Null keeps monetization disabled, which is the default for tests and for
  /// embedders that do not want ads.
  final AdConfig? monetization;

  @override
  State<FlashLightPro> createState() => _FlashLightProState();
}

class _FlashLightProState extends State<FlashLightPro> {
  @override
  void initState() {
    super.initState();
    RouteHelper.updateConfig = widget.updateConfig;
    GetDi.register(
      torchService: widget.torchService,
      torchStateSource: widget.torchStateSource,
      backgroundTorchService: widget.backgroundTorchService,
      shakeService: widget.shakeService,
      shakeMonitorService: widget.shakeMonitorService,
      nativeControlsSource: widget.nativeControlsSource,
      deviceControls: widget.deviceControls,
      settingsRepository: widget.settingsRepository,
      sequencePlayer: widget.sequencePlayer,
      updateGateway: widget.updateGateway,
      updatePolicyStore: widget.updatePolicyStore,
      storeLauncher: widget.storeLauncher,
      updateConfig: widget.updateConfig,
      updateCurrentVersion: widget.updateCurrentVersion,
      updateClock: widget.updateClock,
    );
  }

  @override
  void dispose() {
    GetDi.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppRoot(
      languages: Get.find<LocalizationController>().languages,
      monetization: widget.monetization,
    );
  }
}
