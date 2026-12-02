import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_theme.dart';
import '../state/app_scope.dart';
import '../widgets/reward_gallery.dart';
import 'auth_gate.dart';

class OnboardingScreen extends StatefulWidget {
  /// [replay] = true, когда экран открыт из профиля: после прохождения закрываем.
  const OnboardingScreen({super.key, this.replay = false});

  final bool replay;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  // Заголовки и подписи нарисованы в локализованных картинках.
  List<AssetImage> _pages = const [];

  List<AssetImage> _localizedPages(int lang) {
    final suffix = lang == 1 ? '_kk' : lang == 2 ? '_en' : '';
    return List.generate(
      3,
      (i) => AssetImage('assets/onbording_${i + 1}$suffix.png'),
      growable: false,
    );
  }

  final _controller = PageController();
  int _page = 0;
  bool _finishing = false;

  int get _pageCount => _pages.length + 1;

  bool get _isLast => _page == _pageCount - 1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _pages = _localizedPages(AppScope.of(context).lang);
    for (final p in _pages) {
      precacheImage(p, context);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _finish() {
    if (_finishing) return;
    _finishing = true;
    AppScope.read(context).finishIntro();
    if (widget.replay) {
      Navigator.pop(context);
    } else {
      Navigator.pushAndRemoveUntil(
        context,
        PageRouteBuilder(
          transitionDuration: MediaQuery.of(context).disableAnimations
              ? Duration.zero : const Duration(milliseconds: 850),
          pageBuilder: (_, __, ___) => const AuthGate(),
          transitionsBuilder: (_, animation, __, child) {
            final motion = animation.drive(CurveTween(curve: Curves.easeOutCubic));
            return FadeTransition(
              opacity: motion,
              child: SlideTransition(
                position: motion.drive(Tween<Offset>(begin: const Offset(0, 0.055), end: Offset.zero)),
                child: ScaleTransition(
                  scale: motion.drive(Tween<double>(begin: 0.97, end: 1)),
                  child: child,
                ),
              ),
            );
          },
        ),
        (_) => false,
      );
    }
  }

  void _next() {
    if (_isLast) {
      _finish();
    } else {
      _controller.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppScope.of(context).t;
    final size = MediaQuery.sizeOf(context);
    final topInset = MediaQuery.paddingOf(context).top;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: darkBg,
      ),
      child: Scaffold(
        backgroundColor: darkBg,
        body: Stack(
          fit: StackFit.expand,
          children: [
            PageView.builder(
              controller: _controller,
              itemCount: _pageCount,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (_, i) => i == _pages.length
                  ? _RewardsIntro(t: t)
                  : SizedBox.expand(
                      child: Image(image: _pages[i], fit: BoxFit.cover),
                    ),
            ),

            // «Пропустить» — над золотой рамкой, чтобы не наезжать на неё
            Positioned(
              top: topInset + 2,
              right: size.width * 0.06,
              child: TextButton(
                onPressed: _finish,
                style: TextButton.styleFrom(
                  foregroundColor: Colors.white.withOpacity(0.75),
                  textStyle: const TextStyle(fontSize: 14),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(t('Пропустить', 'Өткізу', 'Skip')),
              ),
            ),

            // Точки (как на макете: ~84% высоты)
            Positioned(
              left: 0,
              right: 0,
              top: size.height * 0.84 - 4,
              child: _Dots(count: _pageCount, current: _page),
            ),

            // Кнопка (как на макете: центр ~91.5% высоты)
            Positioned(
              left: size.width * 0.115,
              right: size.width * 0.115,
              top: size.height * 0.915 - 27,
              child: _GoldButton(
                label: _isLast
                    ? t('Начать', 'Бастау', 'Start')
                    : t('Далее', 'Келесі', 'Next'),
                showArrow: !_isLast,
                onTap: _next,
              ),
            ),
          ],
        ),
      ),
    );
  }
}


/// The fourth page uses the existing reward photos and localized Flutter text.
/// Fit the complete composition above the shared page dots and action button.
class _RewardsIntro extends StatelessWidget {
  const _RewardsIntro({required this.t});
  final RewardTranslate t;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final w = constraints.maxWidth;
      final h = constraints.maxHeight;
      return DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(center: Alignment(0, -.35), radius: 1.15,
            colors: [Color(0xFF214D3D), Color(0xFF062C24), Color(0xFF101C19)]),
        ),
        child: Stack(children: [
          Positioned(
            left: w * .065, right: w * .065, top: h * .075, bottom: h * .055,
            child: DecoratedBox(decoration: BoxDecoration(
              border: Border.all(color: gold.withValues(alpha: .40)),
              borderRadius: BorderRadius.circular(28),
            )),
          ),
          Positioned(
            left: w * .09, right: w * .09, top: h * .115, bottom: h * .185,
            child: FittedBox(
              fit: BoxFit.contain,
              child: SizedBox(
                width: 350,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.workspace_premium, color: gold, size: 47),
                    const SizedBox(height: 7),
                    Text(t('Исследуй город,\nполучай награды!', 'Қаланы зертте,\nсыйлықтар ал!', 'Explore the city,\nearn rewards!'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Color(0xFFF2E3BD), fontSize: 28, height: 1.12, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 12),
                    _IntroStep(icon: Icons.place_outlined, text: t('Посети все 10 локаций', 'Барлық 10 нысанға бар', 'Visit all 10 landmarks')),
                    _IntroStep(icon: Icons.emoji_events_outlined, text: t('Достигни 10 уровня', '10-деңгейге жет', 'Reach level 10')),
                    _IntroStep(icon: Icons.add_a_photo_outlined, text: t('Оставь 10 отзывов с фото', '10 фотосуретті пікір қалдыр', 'Write 10 reviews with photos')),
                    const SizedBox(height: 14),
                    RewardGallery(t: t, compact: true),
                    const SizedBox(height: 12),
                    Text(t('Выбери подарок и отправь заявку. Выдача — после проверки и при наличии наград.',
                      'Сыйлықты таңдап, өтінім жібер. Сыйлық тексеруден кейін және қолжетімді болса беріледі.',
                      'Choose a gift and submit a request. Rewards depend on approval and availability.'),
                      textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFFDED5BF), fontSize: 13, height: 1.3)),
                  ],
                ),
              ),
            ),
          ),
        ]),
      );
    });
  }
}

class _IntroStep extends StatelessWidget {
  const _IntroStep({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(icon, color: gold, size: 19),
      const SizedBox(width: 8),
      Flexible(child: Text(text, style: const TextStyle(fontSize: 15, height: 1.2, color: Color(0xFFF2E3BD)))),
    ]),
  );
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (int i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            margin: const EdgeInsets.symmetric(horizontal: 5),
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i == current
                  ? const Color(0xFFF2E3BD)
                  : Colors.white.withOpacity(0.25),
            ),
          ),
      ],
    );
  }
}

class _GoldButton extends StatelessWidget {
  const _GoldButton({
    required this.label,
    required this.onTap,
    this.showArrow = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool showArrow;

  static const _radius = 27.0;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Ink(
        height: 54,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFD8BF86), Color(0xFFB8975A)],
          ),
          borderRadius: BorderRadius.circular(_radius),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.35),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(_radius),
          onTap: onTap,
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: darkBg,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (showArrow) ...[
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward, size: 19, color: darkBg),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}