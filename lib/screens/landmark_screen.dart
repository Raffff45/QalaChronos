import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/app_theme.dart';
import '../core/routes.dart';
import '../data/landmark.dart';
import '../state/app_scope.dart';
import '../widgets/landmark_avatar.dart';
import '../widgets/landmark_background.dart';
import '../widgets/wide_button.dart';

/// Страница здания: свой фон, описание, интересные факты и хроника событий.
class LandmarkScreen extends StatelessWidget {
  const LandmarkScreen({super.key, required this.landmark});

  final Landmark landmark;

  static const _panoramaUrl = 'https://yandex.kz/maps/ru/162/almaty/panorama/';

  Future<void> _openPanorama() {
    return launchUrl(
      Uri.parse(_panoramaUrl),
      mode: LaunchMode.externalApplication,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final t = state.t;
    final lang = state.lang;
    final isFav = state.isFav(landmark.id);
    final isSeen = state.isSeen(landmark.id);
    final topPad = MediaQuery.paddingOf(context).top + kToolbarHeight;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        actions: [
          IconButton(
            tooltip: isFav
                ? t('Убрать из избранного', 'Таңдаулыдан жою', 'Remove favorite')
                : t('В избранное', 'Таңдаулыға', 'Favorite'),
            onPressed: () => state.toggleFav(landmark.id),
            icon: Icon(
              isFav ? Icons.favorite : Icons.favorite_border,
              color: gold,
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(child: LandmarkBackground(landmark)),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                padding: EdgeInsets.fromLTRB(20, topPad + 8, 20, 36),
                children: [
                  Center(
                    child: LandmarkAvatar(landmark, size: 168, borderWidth: 3),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    landmark.name(lang),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: gold,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Center(child: _YearChip(landmark.year)),
                  const SizedBox(height: 16),
                  Text(
                    landmark.description(lang),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 15,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: _ActionTile(
                          icon: Icons.view_in_ar_outlined,
                          label: t('3D-модель', '3D-модель', '3D model'),
                          onTap: () => openArchitecture(context, landmark),
                        ),
                      ),
                      if (landmark.hasThenNow) ...[
                        const SizedBox(width: 10),
                        Expanded(
                          child: _ActionTile(
                            icon: Icons.history,
                            label: t('Раньше и сейчас', 'Бұрын және қазір', 'Then and now'),
                            onTap: () => openTimeMachine(context),
                          ),
                        ),
                      ],
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ActionTile(
                          icon: Icons.panorama_photosphere_outlined,
                          label: t('Панорама', 'Панорама', 'Panorama'),
                          onTap: _openPanorama,
                        ),
                      ),
                    ],
                  ),
                  if (landmark.facts.isNotEmpty) ...[
                    const SizedBox(height: 28),
                    _SectionHeader(
                      icon: Icons.lightbulb_outline,
                      text: t('Интересные факты', 'Қызықты деректер', 'Interesting facts'),
                    ),
                    const SizedBox(height: 12),
                    for (int i = 0; i < landmark.facts.length; i++) ...[
                      _FactCard(number: i + 1, text: landmark.fact(i, lang)),
                      const SizedBox(height: 10),
                    ],
                  ],
                  if (landmark.events.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    _SectionHeader(
                      icon: Icons.timeline,
                      text: t('История здания', 'Ғимарат тарихы', 'History'),
                    ),
                    const SizedBox(height: 14),
                    for (int i = 0; i < landmark.events.length; i++)
                      _TimelineItem(
                        event: landmark.events[i],
                        lang: lang,
                        isLast: i == landmark.events.length - 1,
                      ),
                  ],
                  const SizedBox(height: 20),
                  WideButton(
                    isSeen
                        ? t('Изучено', 'Зерттелді', 'Explored')
                        : t('Отметить изученным', 'Зерттелді деп белгілеу', 'Mark explored'),
                    () {
                      if (isSeen) return;
                      state.markSeen(landmark.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(t(
                            'Добавлено в изученное',
                            'Зерттелгендерге қосылды',
                            'Added to explored',
                          )),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _YearChip extends StatelessWidget {
  const _YearChip(this.year);

  final String year;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: darkBg.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: gold.withValues(alpha: 0.6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.calendar_today_outlined, size: 14, color: gold),
          const SizedBox(width: 6),
          Text(
            year,
            style: const TextStyle(
              color: gold,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: darkBg.withValues(alpha: 0.78),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: gold.withValues(alpha: 0.4)),
          ),
          child: Column(
            children: [
              Icon(icon, color: gold, size: 26),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: const TextStyle(
                  color: Color(0xFFF2E3BD),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: gold, size: 22),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: gold,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _FactCard extends StatelessWidget {
  const _FactCard({required this.number, required this.text});

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: darkBg.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: gold.withValues(alpha: 0.28)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: const BoxDecoration(shape: BoxShape.circle, color: gold),
            child: Text(
              '$number',
              style: const TextStyle(
                color: darkBg,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.92),
                fontSize: 14.5,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  const _TimelineItem({
    required this.event,
    required this.lang,
    required this.isLast,
  });

  final HistoryEvent event;
  final int lang;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 20,
            child: Column(
              children: [
                const SizedBox(height: 4),
                Container(
                  width: 12,
                  height: 12,
                  decoration: const BoxDecoration(shape: BoxShape.circle, color: gold),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.only(top: 4),
                      color: gold.withValues(alpha: 0.4),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.year,
                    style: const TextStyle(
                      color: gold,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    event.text(lang),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 14.5,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}