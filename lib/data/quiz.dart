/// Вариант ответа. Тексты: ru, kk, en.
class QuizOption {
  const QuizOption(List<String> texts)
      : _texts = texts,
        _same = null;

  /// Один и тот же текст на всех языках (числа, годы, названия).
  const QuizOption.same(String text)
      : _texts = null,
        _same = text;

  final List<String>? _texts;
  final String? _same;

  /// Тексты по языкам: ru, kk, en.
  List<String> get texts => _texts ?? [_same!, _same!, _same!];

  String text(int lang) => _same ?? _texts![lang];
}

/// Вопрос викторины. Вопрос: ru, kk, en. [correct] - индекс верного варианта в [options].
class QuizQuestion {
  const QuizQuestion({
    required this.question,
    required this.options,
    required this.correct,
  });

  final List<String> question;
  final List<QuizOption> options;
  final int correct;

  String text(int lang) => question[lang];
}