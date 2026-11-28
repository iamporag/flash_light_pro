import 'dart:async';

import 'package:flash_light_pro/core/config/feature_config.dart';
import 'package:flash_light_pro/data/model/light_mode.dart';
import 'package:flash_light_pro/data/model/ad_models.dart';
import 'package:flash_light_pro/view/base/monetization_native_ad.dart';
import 'package:flash_light_pro/view/base/monetization_scope.dart';
import 'package:flash_light_pro/view/base/privacy_options_tile.dart';
import 'package:flash_light_pro/view/base/remove_ads_card.dart';
import 'package:flash_light_pro/core/config/app_info.dart';
import 'package:flash_light_pro/data/model/app_language.dart';
import 'package:flash_light_pro/data/model/shake_sensitivity.dart';
import 'package:flash_light_pro/controller/update_controller.dart';
import 'package:flash_light_pro/helper/localization/app_localizations.dart';
import 'package:flash_light_pro/controller/flash_light_controller.dart';
import 'package:flash_light_pro/view/screens/settings/battery_optimization_section.dart';
import 'package:flash_light_pro/helper/route_helper.dart';
import 'package:flash_light_pro/theme/app_colors.dart';
import 'package:flash_light_pro/utils/light_mode_labels.dart';
import 'package:flash_light_pro/utils/localization.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settings),
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
      ),
      body: SafeArea(
        child: Obx(() {
          final state = Get.find<FlashLightController>().rxState.value;
          final bloc = Get.find<FlashLightController>();

          return ListView(
            key: const Key('settings-scroll'),
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
            children: [
              const RemoveAdsCard(),
              _SettingsSection(
                title: l10n.language,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final language in AppLanguage.values)
                        ChoiceChip(
                          key: Key(
                            'settings-language-${language.languageCode}',
                          ),
                          label: Text(_languageName(l10n, language)),
                          selected: state.appLanguage == language,
                          onSelected: (_) {
                            if (state.appLanguage == language) return;
                            _register(context, AdActionId.settingsLanguage);
                            bloc.add(SetAppLanguage(language));
                          },
                        ),
                    ],
                  ),
                ],
              ),
              _SettingsSection(
                title: l10n.appearanceSection,
                children: [
                  SwitchListTile.adaptive(
                    key: const Key('settings-haptics'),
                    contentPadding: EdgeInsets.zero,
                    value: state.hapticsEnabled,
                    onChanged: (value) {
                      if (value == state.hapticsEnabled) return;
                      _register(context, AdActionId.settingsHaptics);
                      bloc.add(SetHapticsEnabled(value));
                    },
                    title: Text(l10n.haptics),
                    subtitle: Text(l10n.hapticsSubtitle),
                  ),
                  const Divider(height: 1),
                  SwitchListTile.adaptive(
                    key: const Key('settings-reduce-animations'),
                    contentPadding: EdgeInsets.zero,
                    value: state.reduceAnimations,
                    onChanged: (value) {
                      if (value == state.reduceAnimations) return;
                      _register(context, AdActionId.settingsReduceAnimations);
                      bloc.add(SetReduceAnimations(value));
                    },
                    title: Text(l10n.reduceAnimations),
                    subtitle: Text(l10n.reduceAnimationsSubtitle),
                  ),
                ],
              ),
              if (FeatureConfig.shakeToToggle)
                _SettingsSection(
                  title: l10n.motionSection,
                  children: [
                    SwitchListTile.adaptive(
                      key: const Key('settings-shake'),
                      contentPadding: EdgeInsets.zero,
                      value: state.shakeEnabled,
                      onChanged: (value) => bloc.add(SetShakeEnabled(value)),
                      title: Text(l10n.shakeToToggle),
                      subtitle: Text(
                        state.shakeEnabled
                            ? l10n.shakeSubtitleOn
                            : l10n.shakeSubtitleOff,
                      ),
                    ),
                    if (state.shakeEnabled) ...[
                      const SizedBox(height: 8),
                      Text(
                        l10n.shakeSensitivity,
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final sensitivity in ShakeSensitivity.values)
                            ChoiceChip(
                              key: Key(
                                'settings-sensitivity-${sensitivity.name}',
                              ),
                              label: Text(_sensitivityName(l10n, sensitivity)),
                              selected: state.shakeSensitivity == sensitivity,
                              onSelected: (_) =>
                                  bloc.add(SetShakeSensitivity(sensitivity)),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _ShakeMonitoringNote(state: state),
                    ],
                  ],
                ),
              _SettingsSection(
                title: l10n.defaultMode,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.defaultModeSubtitle,
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12.5,
                            height: 1.4,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      DropdownButton<LightMode>(
                        key: const Key('settings-default-mode'),
                        value: state.selectedMode,
                        underline: const SizedBox.shrink(),
                        borderRadius: BorderRadius.circular(14),
                        dropdownColor: AppColors.surfaceHigh,
                        items: [
                          for (final mode in enabledLightModes)
                            DropdownMenuItem(
                              value: mode,
                              child: Text(
                                modeChipLabel(mode, l10n),
                                style: const TextStyle(fontSize: 13),
                              ),
                            ),
                        ],
                        onChanged: (mode) {
                          if (mode == null || mode == state.selectedMode) {
                            return;
                          }
                          _register(context, AdActionId.settingsDefaultMode);
                          bloc.add(SelectLightMode(mode));
                        },
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  SwitchListTile.adaptive(
                    key: const Key('settings-keep-awake'),
                    contentPadding: EdgeInsets.zero,
                    value: state.keepScreenAwake,
                    onChanged: (value) {
                      if (value == state.keepScreenAwake) return;
                      _register(context, AdActionId.settingsKeepScreenAwake);
                      bloc.add(SetKeepScreenAwake(value));
                    },
                    title: Text(l10n.keepScreenAwake),
                    subtitle: Text(l10n.keepScreenAwakeSubtitle),
                  ),
                ],
              ),
              if (FeatureConfig.backgroundTorch)
                _SettingsSection(
                  title: l10n.backgroundSection,
                  children: [
                    SwitchListTile.adaptive(
                      key: const Key('settings-background-torch'),
                      contentPadding: EdgeInsets.zero,
                      value: state.backgroundTorchEnabled,
                      onChanged: state.backgroundTorchSupported
                          ? (value) => bloc.add(SetBackgroundTorch(value))
                          : null,
                      title: Text(l10n.keepFlashlightOnBackground),
                      subtitle: Text(
                        !state.backgroundTorchSupported
                            ? l10n.keepFlashlightOnBackgroundUnsupported
                            : state.backgroundTorchEnabled &&
                                  !state.backgroundNotificationsEnabled
                            ? l10n.backgroundNotificationsOff
                            : l10n.keepFlashlightOnBackgroundSubtitle,
                      ),
                    ),
                  ],
                ),
              const BatteryOptimizationSection(),
              _SettingsSection(
                title: l10n.aboutSection,
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.info_outline_rounded,
                      color: AppColors.accent,
                    ),
                    title: Text(l10n.appInfo),
                    subtitle: Text(l10n.versionLabel(AppInfo.fullVersion)),
                  ),
                  const Divider(height: 1),
                  const PrivacyOptionsTile(),
                  ListTile(
                    key: const Key('settings-privacy'),
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.lock_outline_rounded,
                      color: AppColors.accent,
                    ),
                    title: Text(l10n.privacyPolicy),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => unawaited(_openPrivacyPolicy(context)),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    key: const Key('settings-terms'),
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.gavel_rounded,
                      color: AppColors.accent,
                    ),
                    title: Text(l10n.termsAndConditions),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => unawaited(_openTerms(context)),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    key: const Key('settings-licenses'),
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.description_outlined,
                      color: AppColors.accent,
                    ),
                    title: Text(l10n.openSourceLicenses),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => unawaited(_openLicenses(context)),
                  ),
                ],
              ),
              if (FeatureConfig.appUpdates)
                _SettingsSection(
                  title: l10n.settingsUpdates,
                  children: const [_UpdateSettingsTile()],
                ),
              const MonetizationNativeAd(placement: AdPlacement.settingsNative),
              ExpansionTile(
                key: const Key('settings-device-notes'),
                tilePadding: EdgeInsets.zero,
                shape: const Border(),
                collapsedShape: const Border(),
                title: Text(
                  l10n.permissionsTitle,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                children: [
                  _NoteBlock(text: l10n.permissionsBody),
                  _NoteBlock(text: l10n.volumeButtonsTitle, title: true),
                  _NoteBlock(text: l10n.volumeButtonsBody),
                  _NoteBlock(text: l10n.iosLimitationsTitle, title: true),
                  _NoteBlock(text: l10n.iosLimitationsBody),
                ],
              ),
              const SizedBox(height: 18),
              Center(
                child: Text(
                  l10n.madeOffline,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11.5,
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  /// Utility-screen navigation counts as one eligible action when it is
  /// opened and one when it is left. The cycle is centralised in
  /// [AdClickFrequencyManager]; this page never shows an ad directly.
  Future<void> _openPrivacyPolicy(BuildContext context) async {
    _register(context, AdActionId.openPrivacyPolicy);
    await RouteHelper.toPrivacyPolicy<void>();
    if (!context.mounted) return;
    _register(context, AdActionId.closePrivacyPolicy);
  }

  Future<void> _openTerms(BuildContext context) async {
    _register(context, AdActionId.openTerms);
    await RouteHelper.toTerms<void>();
    if (!context.mounted) return;
    _register(context, AdActionId.closeTerms);
  }

  Future<void> _openLicenses(BuildContext context) async {
    final l10n = context.l10n;
    _register(context, AdActionId.openLicenses);
    await RouteHelper.toLicenses<void>(
      applicationName: l10n.appName,
      applicationVersion: AppInfo.fullVersion,
    );
    if (!context.mounted) return;
    _register(context, AdActionId.closeLicenses);
  }

  void _register(BuildContext context, AdActionId action) {
    unawaited(
      MonetizationScope.maybeOf(context)?.registerEligibleAction(action),
    );
  }

  String _languageName(AppLocalizations l10n, AppLanguage language) {
    return switch (language) {
      AppLanguage.english => l10n.languageEnglish,
      AppLanguage.bengali => l10n.languageBengali,
    };
  }

  String _sensitivityName(AppLocalizations l10n, ShakeSensitivity sensitivity) {
    return switch (sensitivity) {
      ShakeSensitivity.low => l10n.sensitivityLow,
      ShakeSensitivity.medium => l10n.sensitivityMedium,
      ShakeSensitivity.high => l10n.sensitivityHigh,
    };
  }
}

class _UpdateSettingsTile extends StatelessWidget {
  const _UpdateSettingsTile();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    final controller = Get.find<UpdateController>();
    return Obx(() {
      final state = controller.rxState.value;
      final cubit = controller;
      final action = _actionFor(state, cubit, l10n);

      return ListTile(
        key: const Key('settings-updates'),
        contentPadding: EdgeInsets.zero,
        leading: const Icon(
          Icons.system_update_rounded,
          color: AppColors.accent,
        ),
        title: Text(l10n.settingsUpdates),
        subtitle: Text(_statusFor(state, l10n)),
        trailing: action == null
            ? null
            : TextButton(
                key: const Key('settings-updates-action'),
                onPressed: action.run,
                child: Text(action.label),
              ),
      );
    });
  }

  String _statusFor(UpdateState state, AppLocalizations l10n) {
    if (!state.isSupported) return l10n.settingsUpdateStoreManaged;

    return switch (state.phase) {
      UpdatePhase.checking => l10n.settingsUpdateChecking,
      UpdatePhase.downloading => l10n.settingsUpdateDownloading,
      UpdatePhase.downloaded => l10n.settingsUpdateReady,
      UpdatePhase.installing => l10n.settingsUpdateInstalling,
      UpdatePhase.installed => l10n.settingsUpdateInstalled,
      UpdatePhase.upToDate => l10n.settingsUpToDate,
      UpdatePhase.available =>
        state.availableVersionCode == null
            ? l10n.settingsUpdateCheck
            : l10n.settingsUpdateAvailable(state.availableVersionCode!),
      UpdatePhase.idle =>
        state.failure != null
            ? l10n.settingsUpdateFailed
            : l10n.settingsUpToDate,
    };
  }

  _UpdateAction? _actionFor(
    UpdateState state,
    UpdateController cubit,
    AppLocalizations l10n,
  ) {
    if (!state.isSupported) return null;

    return switch (state.phase) {
      UpdatePhase.checking ||
      UpdatePhase.downloading ||
      UpdatePhase.installing ||
      UpdatePhase.installed => null,
      UpdatePhase.downloaded => _UpdateAction(
        label: l10n.settingsUpdateInstall,
        run: () => unawaited(cubit.installFlexibleUpdate()),
      ),
      UpdatePhase.available => _UpdateAction(
        label: l10n.settingsUpdateAction,
        run: () => unawaited(cubit.startUpdate()),
      ),
      UpdatePhase.idle || UpdatePhase.upToDate => _UpdateAction(
        label: l10n.settingsUpdateCheckAction,
        run: () => unawaited(cubit.checkForUpdate(force: true)),
      ),
    };
  }
}

class _UpdateAction {
  const _UpdateAction({required this.label, required this.run});

  final String label;
  final VoidCallback run;
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Material(
        color: AppColors.surface.withValues(alpha: 0.78),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.surfaceBorder),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.accent,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(height: 6),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

class _ShakeMonitoringNote extends StatelessWidget {
  const _ShakeMonitoringNote({required this.state});

  final FlashLightState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    final (icon, text, color) = !state.shakeMonitoringSupported
        ? (
            Icons.phonelink_erase_rounded,
            l10n.shakeBackgroundUnsupported,
            AppColors.textMuted,
          )
        : !state.shakeMonitoringActive
        ? (
            Icons.error_outline_rounded,
            l10n.shakeMonitoringInactive,
            AppColors.textMuted,
          )
        : !state.shakeNotificationsEnabled
        ? (
            Icons.notifications_off_outlined,
            l10n.shakeNotificationsOff,
            AppColors.textMuted,
          )
        : (
            Icons.check_circle_outline_rounded,
            l10n.shakeMonitoringActive,
            AppColors.accent,
          );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(color: color, fontSize: 12.5, height: 1.4),
          ),
        ),
      ],
    );
  }
}

class _NoteBlock extends StatelessWidget {
  const _NoteBlock({required this.text, this.title = false});

  final String text;
  final bool title;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: EdgeInsets.only(top: title ? 12 : 2, bottom: title ? 2 : 8),
        child: Text(
          text,
          style: TextStyle(
            color: title ? AppColors.textPrimary : AppColors.textMuted,
            fontSize: title ? 13.5 : 12.5,
            fontWeight: title ? FontWeight.w600 : FontWeight.w400,
            height: 1.45,
          ),
        ),
      ),
    );
  }
}
