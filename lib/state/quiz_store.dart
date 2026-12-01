import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Лучшие результаты викторин по зданиям (хранятся на телефоне).
/// Отдельный от AppState класс, чтобы не трогать существующее состояние.
class QuizStore extends ChangeNotifier {
  QuizStore._();

  static final QuizStore instance = QuizStore._();

  static const _prefix = 'quiz_best_';

  final Map<String, int> _best = {};
  bool _loaded = false;

  /// Загружает сохранённые результаты (один раз).
  Future<void> load() async {
    if (_loaded) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      for (final key in prefs.getKeys()) {
        if (key.startsWith(_prefix)) {
          _best[key.substring(_prefix.length)] = prefs.getInt(key) ?? 0;
        }
      }
    } catch (_) {
      // Нет доступа к хранилищу: просто работаем без сохранённых результатов.
    }
    _loaded = true;
    notifyListeners();
  }

  /// Лучший результат (число верных ответов) или null, если викторину не проходили.
  int? best(String landmarkId) => _best[landmarkId];

  Future<void> submit(String landmarkId, int score) async {
    final previous = _best[landmarkId] ?? -1;
    if (score > previous) {
      _best[landmarkId] = score;
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('$_prefix$landmarkId', score);
      } catch (_) {}
    }
    notifyListeners();
  }
}