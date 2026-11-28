import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:flash_light_pro/controller/update_controller.dart';
import 'package:flash_light_pro/data/model/update_config.dart';
import 'package:flash_light_pro/controller/flash_light_controller.dart';
import 'package:flash_light_pro/theme/app_colors.dart';
import 'package:flash_light_pro/core/config/feature_config.dart';
import 'package:flash_light_pro/utils/localization.dart';

import 'package:flash_light_pro/view/screens/updates/update_dialog.dart';

/// Presents update prompts above the whole app without touching flashlight
/// state. Optional prompts wait until no light is active; mandatory prompts do
/// too, so SOS or other emergency lighting is never interrupted.
class UpdateGate extends StatefulWidget {
  const UpdateGate({super.key, required this.child, required this.config});

  final Widget child;
  final UpdateConfig config;

  @override
  State<UpdateGate> createState() => _UpdateGateState();
}

class _UpdateGateState extends State<UpdateGate> with WidgetsBindingObserver {
  late final UpdateController _updates;
  late final FlashLightController _flashlight;
  late final StreamSubscription<UpdateState> _updateSubscription;
  late final StreamSubscription<FlashLightState> _flashlightSubscription;
  Object? _lastActiveLight;
  Timer? _startupTimer;
  bool _startupComplete = false;
  bool _dialogVisible = false;
  int? _readyNoticeVersion;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _updates = Get.find<UpdateController>();
    _flashlight = Get.find<FlashLightController>();
    _lastActiveLight = _flashlight.state.activeLight;
    _updateSubscription = _updates.stream.listen(_onUpdateState);
    _flashlightSubscription = _flashlight.stream.listen(_onFlashlightState);

    if (!FeatureConfig.appUpdates) return;
    if (!_updates.state.isSupported) return;

    _startupTimer = Timer(widget.config.startupCheckDelay, () {
      if (!mounted) return;
      _startupComplete = true;
      unawaited(_updates.checkForUpdate());
    });
  }

  @override
  void dispose() {
    _startupTimer?.cancel();
    unawaited(_updateSubscription.cancel());
    unawaited(_flashlightSubscription.cancel());
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || !_startupComplete) return;
    unawaited(_updates.onAppResumed());
  }

  void _onUpdateState(UpdateState state) {
    _scheduleReadyNotice(state);
    _schedulePrompt();
  }

  void _onFlashlightState(FlashLightState state) {
    if (_lastActiveLight == state.activeLight) return;
    _lastActiveLight = state.activeLight;
    _schedulePrompt();
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }

  void _schedulePrompt() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_maybeShowPrompt());
    });
    // A controller state change does not rebuild this gate, so nothing else
    // would request the frame that runs the callback.
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void _scheduleReadyNotice(UpdateState state) {
    if (state.phase != UpdatePhase.downloaded || _dialogVisible) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _maybeShowReadyNotice();
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  Future<void> _maybeShowPrompt() async {
    if (!mounted || _dialogVisible) return;

    final update = _updates.state;
    if (!update.shouldPrompt) return;
    if (update.phase != UpdatePhase.available) {
      // Downloads already in progress were either started from an open dialog
      // or from Settings; never pop a prompt back up after the user hid it.
      return;
    }

    final flashlight = _flashlight.state;
    if (flashlight.activeLight != null) return;

    await _showUpdateDialog(update.isMandatory);
  }

  Future<void> _showUpdateDialog(bool mandatory) async {
    if (!mounted || _dialogVisible) return;

    _dialogVisible = true;
    try {
      await showDialog<void>(
        context: context,
        useRootNavigator: true,
        barrierDismissible: !mandatory,
        builder: (dialogContext) => PopScope(
          canPop: !mandatory,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop && !mandatory) {
              unawaited(_updates.dismissOptional());
            }
          },
          child: UpdateDialog(mandatory: mandatory),
        ),
      );
    } finally {
      _dialogVisible = false;
    }

    if (!mounted) return;
    _maybeShowReadyNotice();

    final update = _updates.state;
    if (update.isMandatory && update.shouldPrompt) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_maybeShowPrompt());
      });
    }
  }

  void _maybeShowReadyNotice() {
    if (!mounted || _dialogVisible) return;

    final update = _updates.state;
    if (!update.isReadyToInstall) return;

    final version = update.availableVersionCode ?? -1;
    if (_readyNoticeVersion == version) return;
    _readyNoticeVersion = version;

    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.updateReadySnack),
          duration: const Duration(seconds: 8),
          backgroundColor: AppColors.surfaceHigh,
          action: SnackBarAction(
            label: l10n.settingsUpdateInstall,
            textColor: AppColors.accent,
            onPressed: () => unawaited(_updates.installFlexibleUpdate()),
          ),
        ),
      );
  }
}
