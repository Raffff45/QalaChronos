import 'dart:math';

import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../data/landmark.dart';
import '../data/quiz.dart';
import '../data/quizzes.dart';
import '../state/app_scope.dart';
import '../state/app_state.dart';
import '../state/quiz_store.dart';
import '../widgets/landmark_background.dart';
import '../widgets/wide_button.dart';

/// Викторина по зданию: 3 вопроса, варианты каждый раз перемешиваются.
/// За 2 и более верных ответа здание засчитывается изученным.
class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key, required this.landmark});

  final Landmark landmark;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  static const _good = Color(0xFF3FA66B);
  static const _bad = Color(0xFFD9534F);

  final _rng = Random();
  late final List<QuizQuestion> _questions;
  late List<int> _order;

  int _q = 0;
  int _score = 0;
  int? _picked; // позиция выбранного варианта на экране
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _questions = quizFor(widget.landmark.id);
    _shuffle();
  }

  void _shuffle() {
    if (_questions.isEmpty) {
      _order = const [];
      return;
    }
    _order = List<int>.generate(_questions[_q].options.length, (i) => i)..shuffle(_rng);
    _picked = null;
  }

  void _pick(int shownIndex) {
    if (_picked != null) return;
    final original = _order[shownIndex];
    setState(() {
      _picked = shownIndex;
      if (original == _questions[_q].correct) _score++;
    });
  }

  Future<void> _next() async {
    if (_q + 1 < _questions.length) {
      setState(() {
        _q++;
        _shuffle();
      });
      return;
    }
    final state = AppScope.read(context);
    setState(() => _done = true);
    await QuizStore.instance.submit(widget.landmark.id, _score);
    if (_score >= 2) state.markSeen(widget.landmark.id);
  }

  void _restart() {
    setState(() {
      _q = 0;
      _score = 0;
      _done = false;
      _shuffle();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final t = state.t;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(t('Викторина', 'Викторина', 'Quiz')),
      ),
      body: Stack(
        children: [
          Positioned.fill(child: LandmarkBackground(widget.landmark)),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: _questions.isEmpty
                    ? Center(
                        child: Text(t(
                          'Вопросы для этого здания скоро появятся.',
                          'Бұл ғимараттың сұрақтары жақында қосылады.',
                          'Questions for this building are coming soon.',
                        )),
                      )
                    : (_done ? _buildResult(state) : _buildQuestion(state)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestion(AppState state) {
    final t = state.t;
    final lang = state.lang;
    final question = _questions[_q];
    final answered = _picked != null;
    final isLast = _q + 1 == _questions.length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, kToolbarHeight, 20, 28),
      children: [
        Row(
          children: [
            for (int i = 0; i < _questions.length; i++)
              Expanded(
                child: Container(
                  height: 5,
                  margin: EdgeInsets.only(right: i == _questions.length - 1 ? 0 : 6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(3),
                    color: i <= _q ? gold : gold.withValues(alpha: 0.25),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          t(
            'Вопрос ${_q + 1} из ${_questions.length}',
            'Сұрақ ${_q + 1} / ${_questions.length}',
            'Question ${_q + 1} of ${_questions.length}',
          ),
          style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 13),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: darkBg.withValues(alpha: 0.82),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: gold.withValues(alpha: 0.35)),
          ),
          child: Text(
            question.text(lang),
            style: const TextStyle(
              color: Color(0xFFF2E3BD),
              fontSize: 19,
              fontWeight: FontWeight.w700,
              height: 1.3,
            ),
          ),
        ),
        const SizedBox(height: 16),
        for (int i = 0; i < _order.length; i++) ...[
          _OptionButton(
            letter: String.fromCharCode(65 + i),
            text: question.options[_order[i]].text(lang),
            status: !answered
                ? _OptionStatus.idle
                : (_order[i] == question.correct
                    ? _OptionStatus.correct
                    : (i == _picked ? _OptionStatus.wrong : _OptionStatus.dimmed)),
            onTap: () => _pick(i),
          ),
          const SizedBox(height: 10),
        ],
        if (answered) ...[
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(
                _order[_picked!] == question.correct ? Icons.check_circle : Icons.cancel,
                color: _order[_picked!] == question.correct ? _good : _bad,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _order[_picked!] == question.correct
                      ? t('Верно!', 'Дұрыс!', 'Correct!')
                      : t('Неверно. Верный ответ подсвечен.', 'Қате. Дұрыс жауап көрсетілді.',
                          'Not quite. The correct answer is highlighted.'),
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          WideButton(
            isLast
                ? t('Результат', 'Нәтиже', 'Result')
                : t('Далее', 'Келесі', 'Next'),
            _next,
          ),
        ],
      ],
    );
  }

  Widget _buildResult(AppState state) {
    final t = state.t;
    final total = _questions.length;
    final String message;
    if (_score == total) {
      message = t(
        'Отлично! Вы настоящий знаток этого здания.',
        'Тамаша! Сіз бұл ғимаратты жақсы білесіз.',
        'Excellent! You really know this building.',
      );
    } else if (_score >= 2) {
      message = t(
        'Хороший результат. Здание отмечено изученным.',
        'Жақсы нәтиже. Ғимарат зерттелген деп белгіленді.',
        'Good result. The building is marked as explored.',
      );
    } else {
      message = t(
        'Попробуйте ещё раз: ответы есть в разделе «Интересные факты».',
        'Қайта көріңіз: жауаптар «Қызықты деректер» бөлімінде.',
        'Try again: the answers are in the "Interesting facts" section.',
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, kToolbarHeight + 16, 20, 28),
      children: [
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 28),
            decoration: BoxDecoration(
              color: darkBg.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: gold.withValues(alpha: 0.5)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (int i = 0; i < total; i++)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: Icon(
                          i < _score ? Icons.star_rounded : Icons.star_border_rounded,
                          color: gold,
                          size: 44,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  '$_score / $total',
                  style: const TextStyle(
                    color: gold,
                    fontSize: 44,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white, fontSize: 16, height: 1.4),
        ),
        const SizedBox(height: 24),
        WideButton(t('Пройти ещё раз', 'Қайта өту', 'Try again'), _restart),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              foregroundColor: gold,
              side: BorderSide(color: gold.withValues(alpha: 0.6)),
              padding: const EdgeInsets.all(14),
            ),
            child: Text(t('К зданию', 'Ғимаратқа', 'Back to the building')),
          ),
        ),
      ],
    );
  }
}

enum _OptionStatus { idle, correct, wrong, dimmed }

class _OptionButton extends StatelessWidget {
  const _OptionButton({
    required this.letter,
    required this.text,
    required this.status,
    required this.onTap,
  });

  final String letter;
  final String text;
  final _OptionStatus status;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    Color border;
    Color fill;
    Color badge;
    switch (status) {
      case _OptionStatus.correct:
        border = _QuizScreenState._good;
        fill = _QuizScreenState._good.withValues(alpha: 0.22);
        badge = _QuizScreenState._good;
        break;
      case _OptionStatus.wrong:
        border = _QuizScreenState._bad;
        fill = _QuizScreenState._bad.withValues(alpha: 0.22);
        badge = _QuizScreenState._bad;
        break;
      case _OptionStatus.dimmed:
        border = gold.withValues(alpha: 0.15);
        fill = darkBg.withValues(alpha: 0.6);
        badge = gold.withValues(alpha: 0.35);
        break;
      case _OptionStatus.idle:
        border = gold.withValues(alpha: 0.45);
        fill = darkBg.withValues(alpha: 0.82);
        badge = gold;
        break;
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: status == _OptionStatus.idle ? onTap : null,
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border, width: 1.4),
          ),
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(shape: BoxShape.circle, color: badge),
                child: Text(
                  letter,
                  style: const TextStyle(
                    color: darkBg,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  text,
                  style: TextStyle(
                    color: Colors.white.withValues(
                      alpha: status == _OptionStatus.dimmed ? 0.5 : 0.95,
                    ),
                    fontSize: 15.5,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}