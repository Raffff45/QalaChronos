import 'package:flutter/material.dart';

import '../core/app_theme.dart';

typedef RewardTranslate = String Function(String, String, String);

/// A read-only preview. Selecting and claiming a reward remain in RewardsScreen.
class RewardGallery extends StatelessWidget {
  const RewardGallery({super.key, required this.t, this.compact = false});

  final RewardTranslate t;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final items = <String, String>{
      'hoodie': t('Худи', 'Худи', 'Hoodie'),
      'tshirt': t('Футболка', 'Футболка', 'T-shirt'),
      'mug': t('Кружка', 'Кесе', 'Mug'),
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final item in items.entries) ...[
              if (item.key != items.keys.first) const SizedBox(width: 8),
              Expanded(
                child: _GiftTile(asset: item.key, label: item.value),
              ),
            ],
          ],
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: panelBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: gold.withValues(alpha: .35)),
          ),
          child: Row(
            children: [
              SizedBox(
                width: compact ? 76 : 100,
                child: const _RewardPhoto(asset: 'bonus'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t('Бонус к любому подарку', 'Әр сыйлыққа қосымша', 'Bonus with every gift'),
                      style: const TextStyle(color: gold, fontWeight: FontWeight.w700, fontSize: 13)),
                    const SizedBox(height: 5),
                    Text(t('Именные блокнот и ручка, грамота путешественника',
                      'Атаулы блокнот пен қалам, саяхатшы грамотасы',
                      'Personalized notebook and pen, traveler certificate'),
                      style: const TextStyle(fontSize: 12, height: 1.3)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _GiftTile extends StatelessWidget {
  const _GiftTile({required this.asset, required this.label});
  final String asset, label;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: panelBg,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: gold.withValues(alpha: .35)),
    ),
    clipBehavior: Clip.antiAlias,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _RewardPhoto(asset: asset),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 8),
          child: Text(label, textAlign: TextAlign.center, maxLines: 2,
            style: const TextStyle(color: gold, fontSize: 12, fontWeight: FontWeight.w600)),
        ),
      ],
    ),
  );
}

class _RewardPhoto extends StatelessWidget {
  const _RewardPhoto({required this.asset});
  final String asset;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 4 / 5,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(9),
      child: Image.asset(
        'assets/rewards/$asset.jpg',
        width: double.infinity,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => const ColoredBox(
          color: darkBg,
          child: Center(child: Icon(Icons.card_giftcard, color: gold, size: 32)),
        ),
      ),
    ),
  );
}
