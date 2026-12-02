import '../widgets/visit_checkin.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/app_theme.dart';
import '../core/routes.dart';
import '../data/landmark.dart';
import '../data/quizzes.dart';
import '../services/audio_guide.dart';
import '../state/app_scope.dart';
import '../state/quiz_store.dart';
import '../widgets/landmark_avatar.dart';
import '../widgets/landmark_background.dart';
import '../widgets/landmark_reviews.dart';
import '../widgets/wide_button.dart';
import 'quiz_screen.dart';

/// Страница здания: свой фон, аудиогид, описание, интересные факты, хроника и викторина.
class LandmarkScreen extends StatefulWidget {
  const LandmarkScreen({super.key, required this.landmark});

  final Landmark landmark;

  @override
  State<LandmarkScreen> createState() => _LandmarkScreenState();
}

class _LandmarkScreenState extends State<LandmarkScreen> {
  static const _panoramaUrl = 'https://yandex.kz/maps/ru/162/almaty/panorama/';
  static const _audioLanguages = ['ru', 'kk', 'en'];

  final _audio = AudioGuideController();

  Landmark get _l => widget.landmark;

  @override
  void initState() {
    super.initState();
    QuizStore.instance.load();
  }

  @override
  void dispose() {
    _audio.dispose(); // останавливает озвучку при выходе со страницы
    super.dispose();
  }

  Future<void> _openPanorama() {
    return launchUrl(
      Uri.parse(_panoramaUrl),
      mode: LaunchMode.externalApplication,
    );
  }

  void _toggleAudio(int lang) {
    _audio.toggle(_l.id, _audioLanguages[lang]);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final t = state.t;
    final lang = state.lang;
    final isFav = state.isFav(_l.id);
    final isSeen = state.isSeen(_l.id);
    final topPad = MediaQuery.paddingOf(context).top + kToolbarHeight;
    final quizCount = quizFor(_l.id).length;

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
            onPressed: () => state.toggleFav(_l.id),
            icon: Icon(
              isFav ? Icons.favorite : Icons.favorite_border,
              color: gold,
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(child: LandmarkBackground(_l)),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                padding: EdgeInsets.fromLTRB(20, topPad + 8, 20, 36),
                children: [
                  Center(child: LandmarkAvatar(_l, size: 168, borderWidth: 3)),
                  const SizedBox(height: 18),
                  Text(
                    _l.name(lang),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: gold,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Center(child: _YearChip(_l.year)),
                  const SizedBox(height: 16),
                  Text(
                    _l.description(lang),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 15,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Аудиогид
                  ListenableBuilder(
                    listenable: _audio,
                    builder: (context, _) => _AudioCard(
                      controller: _audio,
                      onToggle: () => _toggleAudio(lang),
                      title: t('Аудиогид', 'Аудиогид', 'Audio guide'),
                      idleText: t(
                        'Послушайте историю этого здания',
                        'Осы ғимараттың тарихын тыңдаңыз',
                        'Listen to the story of this building',
                      ),
                      errorText: switch (_audio.error) {
                        AudioGuideError.none => null,
                        AudioGuideError.notAvailable => t(
                            'Озвучка на этом языке пока недоступна.',
                            'Бұл тілдегі аудиогид әзірге қолжетімсіз.',
                            'Audio for this language is not available yet.',
                          ),
                        AudioGuideError.failed => t(
                            'Не удалось включить озвучку.',
                            'Дыбыстауды қосу мүмкін болмады.',
                            'Could not start the audio guide.',
                          ),
                      },
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Действия
                  ListenableBuilder(
                    listenable: QuizStore.instance,
                    builder: (context, _) {
                      final best = QuizStore.instance.best(_l.id);
                      return Row(
                        children: [
                          Expanded(
                            child: _ActionTile(
                              icon: Icons.view_in_ar_outlined,
                              label: t('3D-модель', '3D-модель', '3D model'),
                              onTap: () => openArchitecture(context, _l),
                            ),
                          ),
                          if (_l.hasThenNow) ...[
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
                          if (quizCount > 0) ...[
                            const SizedBox(width: 10),
                            Expanded(
                              child: _ActionTile(
                                icon: Icons.quiz_outlined,
                                label: t('Викторина', 'Викторина', 'Quiz'),
                                badge: best == null ? null : '$best/$quizCount',
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => QuizScreen(landmark: _l),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      );
                    },
                  ),

                  if (_l.facts.isNotEmpty) ...[
                    const SizedBox(height: 28),
                    _SectionHeader(
                      icon: Icons.lightbulb_outline,
                      text: t('Интересные факты', 'Қызықты деректер', 'Interesting facts'),
                    ),
                    const SizedBox(height: 12),
                    for (int i = 0; i < _l.facts.length; i++) ...[
                      _FactCard(number: i + 1, text: _l.fact(i, lang)),
                      const SizedBox(height: 10),
                    ],
                  ],
                  if (_l.events.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    _SectionHeader(
                      icon: Icons.timeline,
                      text: t('История здания', 'Ғимарат тарихы', 'History'),
                    ),
                    const SizedBox(height: 14),
                    for (int i = 0; i < _l.events.length; i++)
                      _TimelineItem(
                        event: _l.events[i],
                        lang: lang,
                        isLast: i == _l.events.length - 1,
                      ),
                  ],
                  const SizedBox(height: 20),
                  WideButton(
                    isSeen
                        ? t('Изучено', 'Зерттелді', 'Explored')
                        : t('Отметить изученным', 'Зерттелді деп белгілеу', 'Mark explored'),
                    () {
                      if (isSeen) return;
                      state.markSeen(_l.id);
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
                  const SizedBox(height: 24),
                  VisitCheckIn(key: ValueKey('visit_${_l.id}'), landmark: _l),
                  const SizedBox(height: 16),
                  LandmarkReviews(key: ValueKey(_l.id), landmarkId: _l.id),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Карточка аудиогида: воспроизведение MP3, пауза и перемотка.
class _AudioCard extends StatelessWidget {
  const _AudioCard({
    required this.controller,
    required this.onToggle,
    required this.title,
    required this.idleText,
    required this.errorText,
  });

  final AudioGuideController controller;
  final VoidCallback onToggle;
  final String title;
  final String idleText;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final playing = controller.playing;
    String time(Duration value) {
      final minutes = value.inMinutes;
      final seconds = (value.inSeconds % 60).toString().padLeft(2, '0');
      return '$minutes:$seconds';
    }
    final subtitle = controller.hasTrack
        ? '${time(controller.position)} / ${time(controller.duration)}'
        : idleText;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
      decoration: BoxDecoration(
        color: darkBg.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: gold.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Material(
                color: gold,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: controller.busy ? null : onToggle,
                  child: SizedBox(
                    width: 48,
                    height: 48,
                    child: Icon(
                      playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      color: darkBg,
                      size: 30,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.headphones, color: gold, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          title,
                          style: const TextStyle(
                            color: gold,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.75),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              if (controller.hasTrack) ...[
                IconButton(
                  onPressed: controller.busy ? null : () => controller.jump(-10),
                  icon: const Icon(Icons.replay_10_rounded),
                  color: gold,
                  disabledColor: gold.withValues(alpha: 0.3),
                ),
                IconButton(
                  onPressed: controller.busy ? null : () => controller.jump(10),
                  icon: const Icon(Icons.forward_10_rounded),
                  color: gold,
                  disabledColor: gold.withValues(alpha: 0.3),
                ),
              ],
            ],
          ),
          if (controller.hasTrack && controller.duration.inMilliseconds > 0) ...[
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: (controller.position.inMilliseconds /
                    controller.duration.inMilliseconds).clamp(0.0, 1.0).toDouble(),
                minHeight: 4,
                color: gold,
                backgroundColor: gold.withValues(alpha: 0.2),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: controller.busy ? null : controller.cycleSpeed,
                child: Text('${controller.speed}×',
                    style: const TextStyle(color: gold)),
              ),
            ),
          ],
          if (errorText != null) ...[
            const SizedBox(height: 8),
            Text(
              errorText!,
              style: const TextStyle(color: Color(0xFFFFB4A8), fontSize: 12.5),
            ),
          ],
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
    this.badge,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  /// Маленькая подпись золотом под названием (например, лучший результат 3/3)
  final String? badge;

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
              if (badge != null) ...[
                const SizedBox(height: 2),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.star_rounded, color: gold, size: 13),
                    const SizedBox(width: 2),
                    Text(
                      badge!,
                      style: const TextStyle(
                        color: gold,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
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