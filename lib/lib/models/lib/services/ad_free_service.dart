import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AdFreeService extends ChangeNotifier {
  static const _keyExpiryMs = 'ad_free_expiry_ms';
  static const _keyLifetime = 'ad_free_lifetime';
  static const _keyAdsWatched = 'rewarded_ads_watched';
  static const int requiredAdsForUnlock = 3;
  static const int unlockDays = 2;

  // Google Official Test Rewarded Ad Unit ID (Android)
  static const String testRewardedAdUnitId = 'ca-app-pub-3940256099942544/5224354917';
  static const String testBannerAdUnitId = 'ca-app-pub-3940256099942544/6300978111';

  bool _isLifetime = false;
  DateTime? _adFreeExpiry;
  int _adsWatchedCount = 0;
  RewardedAd? _rewardedAd;
  bool _isLoadingAd = false;

  bool get isLifetime => _isLifetime;
  int get adsWatchedCount => _adsWatchedCount;
  bool get isLoadingAd => _isLoadingAd;

  bool get isAdFree {
    if (_isLifetime) return true;
    if (_adFreeExpiry == null) return false;
    return DateTime.now().isBefore(_adFreeExpiry!);
  }

  int get remainingDays {
    if (_isLifetime) return 9999;
    if (!isAdFree || _adFreeExpiry == null) return 0;
    final diff = _adFreeExpiry!.difference(DateTime.now());
    return diff.inDays + (diff.inHours % 24 > 0 ? 1 : 0);
  }

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _isLifetime = prefs.getBool(_keyLifetime) ?? false;
    _adsWatchedCount = prefs.getInt(_keyAdsWatched) ?? 0;
    final expiryMs = prefs.getInt(_keyExpiryMs);
    if (expiryMs != null) {
      _adFreeExpiry = DateTime.fromMillisecondsSinceEpoch(expiryMs);
    }
    notifyListeners();
    loadRewardedAd();
  }

  void loadRewardedAd() {
    if (isAdFree || _isLoadingAd) return;
    _isLoadingAd = true;
    notifyListeners();

    RewardedAd.load(
      adUnitId: testRewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
          _isLoadingAd = false;
          notifyListeners();
        },
        onAdFailedToLoad: (error) {
          _rewardedAd = null;
          _isLoadingAd = false;
          notifyListeners();
        },
      ),
    );
  }

  Future<void> watchRewardedAd({required VoidCallback onUnlocked, VoidCallback? onStepComplete}) async {
    if (_rewardedAd == null) {
      loadRewardedAd();
      return;
    }

    _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _rewardedAd = null;
        loadRewardedAd();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _rewardedAd = null;
        loadRewardedAd();
      },
    );

    await _rewardedAd!.show(
      onUserEarnedReward: (ad, reward) async {
        _adsWatchedCount += 1;
        final prefs = await SharedPreferences.getInstance();
        if (_adsWatchedCount >= requiredAdsForUnlock) {
          _adsWatchedCount = 0;
          final base = isAdFree && _adFreeExpiry != null ? _adFreeExpiry! : DateTime.now();
          _adFreeExpiry = base.add(const Duration(days: unlockDays));
          await prefs.setInt(_keyExpiryMs, _adFreeExpiry!.millisecondsSinceEpoch);
          await prefs.setInt(_keyAdsWatched, 0);
          onUnlocked();
        } else {
          await prefs.setInt(_keyAdsWatched, _adsWatchedCount);
          onStepComplete?.call();
        }
        notifyListeners();
      },
    );
  }

  Future<void> activateLifetime() async {
    _isLifetime = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyLifetime, true);
    notifyListeners();
  }
}
