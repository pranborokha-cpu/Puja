import 'package:flutter/material.dart';
import '../services/ad_free_service.dart';

class AdsFreeScreen extends StatelessWidget {
  final AdFreeService adFreeService;
  const AdsFreeScreen({super.key, required this.adFreeService});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: adFreeService,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('Ads Free')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                elevation: 0,
                color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.5),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Go Ads-free', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      const Text('Enjoy a cleaner, faster and uninterrupted experience.'),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          _BenefitBadge(icon: Icons.block, label: 'No Ads'),
                          _BenefitBadge(icon: Icons.bolt, label: 'Faster'),
                          _BenefitBadge(icon: Icons.star, label: 'Premium'),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Watch ${AdFreeService.requiredAdsForUnlock} Ads -> ${AdFreeService.unlockDays} Days Ads Free',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Progress: ${adFreeService.adsWatchedCount} / ${AdFreeService.requiredAdsForUnlock} ads watched | Remaining: ${adFreeService.remainingDays} days',
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: adFreeService.isLoadingAd
                              ? null
                              : () {
                                  adFreeService.watchRewardedAd(
                                    onStepComplete: () {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Watched ${adFreeService.adsWatchedCount}/${AdFreeService.requiredAdsForUnlock} ads!',
                                          ),
                                        ),
                                      );
                                    },
                                    onUnlocked: () {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('2 Days Ads-Free Unlocked!')),
                                      );
                                    },
                                  );
                                },
                          icon: const Icon(Icons.play_circle_outline),
                          label: Text(adFreeService.isLoadingAd ? 'Loading Ad...' : 'WATCH AD'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _PlanCard(
                title: '1 Year',
                price: '₹460.00',
                description: 'Subscribe to enjoy an ad-free experience across the app for 1 year.',
                buttonText: 'Subscribe',
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Connect Google Play Billing here')),
                  );
                },
              ),
              const SizedBox(height: 16),
              _PlanCard(
                title: 'Lifetime',
                badge: 'BEST VALUE',
                price: '₹1,700.00',
                description: 'Pay once and enjoy an ad-free experience for life—no recurring fees.',
                buttonText: 'Buy Now',
                onPressed: () async {
                  await adFreeService.activateLifetime();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Lifetime Ads-Free Activated (Demo)!')),
                    );
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BenefitBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  const _BenefitBadge({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.green),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _PlanCard extends StatelessWidget {
  final String title;
  final String? badge;
  final String price;
  final String description;
  final String buttonText;
  final VoidCallback onPressed;

  const _PlanCard({
    required this.title,
    this.badge,
    required this.price,
    required this.description,
    required this.buttonText,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.green.shade400, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (badge != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(6)),
                child: Text(badge!, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
              ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                Text(price, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue)),
              ],
            ),
            const SizedBox(height: 8),
            Text(description),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: onPressed,
                child: Text(buttonText),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
