import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:kussiya/theme/theme.dart';

class AdBannerCard extends StatefulWidget {
  const AdBannerCard({
    super.key,
    this.title = 'Sponsored',
    // Google Official Android Test Banner Unit ID
    this.adUnitId = 'ca-app-pub-3940256099942544/6300978111',
  });

  final String title;
  final String adUnitId;

  @override
  State<AdBannerCard> createState() => _AdBannerCardState();
}

class _AdBannerCardState extends State<AdBannerCard> {
  BannerAd? _bannerAd;
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();
    _bannerAd = BannerAd(
      adUnitId: widget.adUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _isLoaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          debugPrint('Ad failed to load: $error');
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    if (!_isLoaded || _bannerAd == null) {
      return const SizedBox.shrink(); // Ad load නොවුණොත් space එක ගන්නේ නැහැ
    }

    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.all(AppSpacing.gutterXs),
      decoration: BoxDecoration(
        color: c.surfaceContainerLow,
        borderRadius: AppRadius.borderLg,
      ),
      width: _bannerAd!.size.width.toDouble(),
      height: _bannerAd!.size.height.toDouble(),
      child: AdWidget(ad: _bannerAd!),
    );
  }
}