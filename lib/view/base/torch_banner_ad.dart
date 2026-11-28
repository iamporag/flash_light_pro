import 'package:flutter/material.dart';

import 'package:flash_light_pro/data/model/ad_models.dart';
import 'package:flash_light_pro/view/base/banner_add.dart';

/// Adaptive banner for torch screens.
///
/// It lives outside the primary interaction area and disappears while a light,
/// SOS, strobe, or morse operation is running. The shared [BannerADD] slot keeps
/// a loaded banner in memory while it is suppressed, so toggling the torch does
/// not request a new ad.
class TorchBannerAd extends StatelessWidget {
  const TorchBannerAd({super.key});

  @override
  Widget build(BuildContext context) {
    return BannerADD(
      placement: AdPlacement.torchBanner,
      adaptive: true,
      builder: (context, ad) => SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 4),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: ad,
        ),
      ),
    );
  }
}
