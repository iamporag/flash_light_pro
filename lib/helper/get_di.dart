import 'package:flash_light_pro/controller/ad_mobs_controller.dart';
import 'package:flash_light_pro/controller/flash_light_controller.dart';
import 'package:flash_light_pro/controller/update_controller.dart';
import 'package:flash_light_pro/core/config/app_info.dart';
import 'package:flash_light_pro/data/api/store_launcher.dart';
import 'package:flash_light_pro/data/api/update_gateway.dart';
import 'package:flash_light_pro/data/model/app_version.dart';
import 'package:flash_light_pro/data/model/update_config.dart';
import 'package:flash_light_pro/data/repository/background_torch_service.dart';
import 'package:flash_light_pro/data/repository/device_controls.dart';
import 'package:flash_light_pro/data/repository/native_controls.dart';
import 'package:flash_light_pro/data/repository/sequence_player.dart';
import 'package:flash_light_pro/data/repository/settings_repository.dart';
import 'package:flash_light_pro/data/repository/shake_monitor_service.dart';
import 'package:flash_light_pro/data/repository/shake_service.dart';
import 'package:flash_light_pro/data/repository/torch_service.dart';
import 'package:flash_light_pro/data/repository/update_policy_store.dart';
import 'package:flash_light_pro/controller/localization_controller.dart';
import 'package:get/get.dart';

/// Wires repositories, controllers, and localization into GetX.
abstract final class GetDi {
  static void register({
    TorchService? torchService,
    TorchStateSource? torchStateSource,
    BackgroundTorchService? backgroundTorchService,
    ShakeService? shakeService,
    ShakeMonitorService? shakeMonitorService,
    NativeControlsSource? nativeControlsSource,
    DeviceControls? deviceControls,
    SettingsRepository? settingsRepository,
    SequencePlayer? sequencePlayer,
    UpdateGateway? updateGateway,
    UpdatePolicyStore? updatePolicyStore,
    StoreLauncher? storeLauncher,
    UpdateConfig updateConfig = const UpdateConfig(),
    AppVersion? updateCurrentVersion,
    DateTime Function()? updateClock,
  }) {
    clear();

    final torch = torchService ?? const MethodChannelTorchService();
    final settings =
        settingsRepository ?? const SharedPreferencesSettingsRepository();
    final gateway = updateGateway ?? const PlayUpdateGateway();
    final policyStore =
        updatePolicyStore ?? const SharedPreferencesUpdatePolicyStore();
    final launcher = storeLauncher ?? const UrlStoreLauncher();

    Get.put<TorchService>(torch, permanent: true);
    Get.put<SettingsRepository>(settings, permanent: true);
    Get.put<UpdateGateway>(gateway, permanent: true);
    Get.put<UpdatePolicyStore>(policyStore, permanent: true);
    Get.put<StoreLauncher>(launcher, permanent: true);

    Get.put<FlashLightController>(
      FlashLightController(
        torchService: torch,
        torchStateSource: torchStateSource ?? EventChannelTorchStateSource(),
        backgroundTorchService: backgroundTorchService,
        shakeService: shakeService ?? SensorShakeService(),
        shakeMonitorService: shakeMonitorService,
        nativeControlsSource:
            nativeControlsSource ?? MethodChannelNativeControls(),
        deviceControls: deviceControls ?? const MethodChannelDeviceControls(),
        settingsRepository: settings,
        sequencePlayer: sequencePlayer,
      ),
      permanent: true,
    );

    Get.put<UpdateController>(
      UpdateController(
        gateway: gateway,
        store: policyStore,
        storeLauncher: launcher,
        config: updateConfig,
        currentVersion:
            updateCurrentVersion ??
            AppVersion.tryParse(AppInfo.fullVersion) ??
            const AppVersion(0, 0, 0),
        clock: updateClock,
      ),
      permanent: true,
    );

    Get.put<LocalizationController>(
      LocalizationController(Get.find<FlashLightController>()),
      permanent: true,
    );

    Get.put<AdMobsController>(AdMobsController(), permanent: true);
  }

  static void clear() {
    _deleteIfRegistered<AdMobsController>();
    _deleteIfRegistered<UpdateController>();
    _deleteIfRegistered<LocalizationController>();
    _deleteIfRegistered<FlashLightController>();
    _deleteIfRegistered<StoreLauncher>();
    _deleteIfRegistered<UpdatePolicyStore>();
    _deleteIfRegistered<UpdateGateway>();
    _deleteIfRegistered<SettingsRepository>();
    _deleteIfRegistered<TorchService>();
  }

  static void _deleteIfRegistered<T>() {
    if (Get.isRegistered<T>()) {
      Get.delete<T>(force: true);
    }
  }
}

/// Bootstraps the app the way `main.dart` expects: dependencies are registered
/// first, and the translation maps are returned for `GetMaterialApp`.
Future<Map<String, Map<String, String>>> init({
  TorchService? torchService,
  TorchStateSource? torchStateSource,
  BackgroundTorchService? backgroundTorchService,
  ShakeService? shakeService,
  ShakeMonitorService? shakeMonitorService,
  NativeControlsSource? nativeControlsSource,
  DeviceControls? deviceControls,
  SettingsRepository? settingsRepository,
  SequencePlayer? sequencePlayer,
  UpdateGateway? updateGateway,
  UpdatePolicyStore? updatePolicyStore,
  StoreLauncher? storeLauncher,
  UpdateConfig updateConfig = const UpdateConfig(),
  AppVersion? updateCurrentVersion,
  DateTime Function()? updateClock,
}) async {
  GetDi.register(
    torchService: torchService,
    torchStateSource: torchStateSource,
    backgroundTorchService: backgroundTorchService,
    shakeService: shakeService,
    shakeMonitorService: shakeMonitorService,
    nativeControlsSource: nativeControlsSource,
    deviceControls: deviceControls,
    settingsRepository: settingsRepository,
    sequencePlayer: sequencePlayer,
    updateGateway: updateGateway,
    updatePolicyStore: updatePolicyStore,
    storeLauncher: storeLauncher,
    updateConfig: updateConfig,
    updateCurrentVersion: updateCurrentVersion,
    updateClock: updateClock,
  );
  return Get.find<LocalizationController>().languages;
}
