/// Google Ad slot එකට data / Ad Unit ID තියාගන්න model එක
class AdBannerData {
  const AdBannerData({
    required this.title,
    this.label = 'Ad · Google Ads',
    this.actionText = 'Visit',
    this.adUnitId, // TODO: google_mobile_ads දාද්දී AdMob Unit ID එක මෙතනට දාන්න
  });

  final String title;
  final String label;
  final String actionText;
  final String? adUnitId;
}