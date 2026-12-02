import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/app_theme.dart';
import '../services/supabase_config.dart';
import '../state/app_scope.dart';

typedef _Tr = String Function(String, String, String);

class LandmarkReviews extends StatefulWidget {
  const LandmarkReviews({super.key, required this.landmarkId});
  final String landmarkId;

  @override
  State<LandmarkReviews> createState() => _LandmarkReviewsState();
}

class _LandmarkReviewsState extends State<LandmarkReviews> {
  static const _table = 'landmark_reviews';
  static const _fields = 'user_id,rating,body,author_name,updated_at';
  static const _pageSize = 20;
  List<Map<String, dynamic>> _rows = [];
  Map<String, dynamic>? _mine;
  int _count = 0;
  double _average = 0;
  bool _loading = true, _failed = false, _busy = false, _more = false;
  int _offset = 0;
  int _request = 0;

  SupabaseClient get _client => Supabase.instance.client;
  String? get _uid => SupabaseConfig.ready ? _client.auth.currentUser?.id : null;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant LandmarkReviews oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.landmarkId != widget.landmarkId) {
      _rows = [];
      _mine = null;
      _count = 0;
      _average = 0;
      _more = false;
      _offset = 0;
      _load();
    }
  }

  bool _valid(int request, String uid) =>
      mounted && request == _request && _uid == uid;

  Future<void> _load({bool append = false}) async {
    final request = ++_request;
    final uid = _uid;
    if (uid == null) {
      if (mounted) setState(() { _loading = false; _failed = true; });
      return;
    }
    final id = widget.landmarkId;
    final start = append ? _offset : 0;
    setState(() { _loading = true; _failed = false; });
    try {
      final summary = await _client.rpc('qala_review_summary',
          params: {'p_landmark_id': id});
      final stat = (summary as List).first as Map;
      final page = await _client.from(_table).select(_fields)
          .eq('landmark_id', id)
          .order('updated_at', ascending: false)
          .order('user_id', ascending: true)
          .range(start, start + _pageSize - 1);
      final mine = await _client.from(_table).select(_fields)
          .eq('landmark_id', id).eq('user_id', uid).maybeSingle();
      if (!_valid(request, uid)) return;
      setState(() {
        final byUser = <String, Map<String, dynamic>>{
          if (append) for (final row in _rows) (row['user_id'] as String): row,
          for (final row in page) (row['user_id'] as String): row,
        };
        _rows = byUser.values.toList();
        _mine = mine;
        _count = (stat['review_count'] as num).toInt();
        _average = (stat['average_rating'] as num).toDouble();
        _offset = start + page.length;
        _more = page.length == _pageSize && _offset < _count;
        _loading = false;
      });
    } catch (error) {
      debugPrint('Reviews load failed: ${error.runtimeType}');
      if (_valid(request, uid)) setState(() { _failed = true; _loading = false; });
    }
  }

  void _message(String text) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _edit(_Tr t) async {
    final uid = _uid;
    if (_busy || _loading || _failed || uid == null) return;
    final id = widget.landmarkId;
    final editing = _mine != null;
    final draft = await showDialog<_ReviewDraft>(
      context: context,
      useRootNavigator: false,
      builder: (_) => _ReviewDialog(t: t, existing: _mine),
    );
    if (!mounted || draft == null || _uid != uid || widget.landmarkId != id) return;
    setState(() => _busy = true);
    try {
      if (editing) {
        await _client.from(_table).update({'rating': draft.rating, 'body': draft.body})
            .eq('landmark_id', id).eq('user_id', uid).select('user_id').single();
      } else {
        await _client.from(_table).insert({
          'landmark_id': id, 'user_id': uid, 'rating': draft.rating, 'body': draft.body,
        });
      }
      if (!mounted || _uid != uid || widget.landmarkId != id) return;
      _message(t('Отзыв сохранён', 'Пікір сақталды', 'Review saved'));
      await _load();
    } catch (error) {
      debugPrint('Review save failed: ${error.runtimeType}');
      if (mounted && _uid == uid && widget.landmarkId == id) {
        _message(t('Не удалось сохранить отзыв. Обновите список и попробуйте снова.',
            'Пікірді сақтау мүмкін болмады. Тізімді жаңартып, қайта көріңіз.',
            'Could not save the review. Refresh and try again.'));
        await _load();
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete(_Tr t) async {
    final uid = _uid;
    if (_busy || _loading || _failed || uid == null || _mine == null) return;
    final id = widget.landmarkId;
    final confirmed = await showDialog<bool>(context: context, useRootNavigator: false, builder: (ctx) => AlertDialog(
      title: Text(t('Удалить свой отзыв?', 'Пікіріңізді жою керек пе?', 'Delete your review?')),
      content: Text(t('Это действие нельзя отменить.', 'Бұл әрекетті қайтару мүмкін емес.', 'This cannot be undone.')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(t('Отмена', 'Бас тарту', 'Cancel'))),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(t('Удалить', 'Жою', 'Delete'))),
      ],
    ));
    if (!mounted || confirmed != true || _uid != uid || widget.landmarkId != id) return;
    setState(() => _busy = true);
    try {
      await _client.from(_table).delete().eq('landmark_id', id).eq('user_id', uid);
      if (mounted && _uid == uid && widget.landmarkId == id) await _load();
    } catch (error) {
      debugPrint('Review delete failed: ${error.runtimeType}');
      if (mounted) _message(t('Не удалось удалить отзыв', 'Пікірді жою мүмкін болмады', 'Could not delete the review'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _tile(Map<String, dynamic> row, _Tr t, {bool own = false}) {
    final name = (row['author_name'] as String? ?? '').trim();
    final date = DateTime.tryParse(row['updated_at'] as String? ?? '')?.toLocal();
    final dateLabel = date == null ? '' : '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
    return Container(
      margin: const EdgeInsets.only(top: 10), padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: darkBg.withValues(alpha: .75), borderRadius: BorderRadius.circular(15),
          border: Border.all(color: gold.withValues(alpha: own ? .5 : .15))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const CircleAvatar(backgroundColor: panelBg, child: Icon(Icons.person_outline, color: gold)),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name.isEmpty ? t('Путешественник', 'Саяхатшы', 'Traveler') : name,
                style: const TextStyle(fontWeight: FontWeight.w700), maxLines: 2, overflow: TextOverflow.ellipsis),
            Text(own ? t('Ваш отзыв', 'Сіздің пікіріңіз', 'Your review') : dateLabel,
                style: const TextStyle(color: Colors.white60, fontSize: 12)),
          ])),
          if (own) IconButton(tooltip: t('Удалить', 'Жою', 'Delete'),
              onPressed: _busy || _loading || _failed ? null : () => _delete(t), icon: const Icon(Icons.delete_outline, color: gold)),
        ]),
        const SizedBox(height: 8),
        _Stars(rating: (row['rating'] as num).toInt()),
        const SizedBox(height: 8),
        Text(row['body'] as String, style: const TextStyle(height: 1.4)),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppScope.of(context).t;
    final uid = _uid;
    final enabled = !_loading && !_busy && !_failed && uid != null;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: darkBg.withValues(alpha: .94),
          border: Border.all(color: gold.withValues(alpha: .35)), borderRadius: BorderRadius.circular(22)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          const Icon(Icons.rate_review_outlined, color: gold), const SizedBox(width: 10),
          Expanded(child: Text(t('Отзывы посетителей', 'Келушілердің пікірлері', 'Visitor reviews'),
            style: const TextStyle(color: gold, fontWeight: FontWeight.w800, fontSize: 19))),
          IconButton(tooltip: t('Обновить', 'Жаңарту', 'Refresh'), onPressed: _loading || _busy ? null : () => _load(),
              icon: const Icon(Icons.refresh, color: gold)),
        ]),
        if (_loading) const LinearProgressIndicator(minHeight: 2),
        if (_failed) ...[
          const SizedBox(height: 10),
          Text(t('Не удалось загрузить отзывы. Проверьте интернет и повторите попытку.',
              'Пікірлерді жүктеу мүмкін болмады. Интернетті тексеріп, қайта көріңіз.',
              'Could not load reviews. Check your connection and try again.')),
          TextButton(onPressed: _busy ? null : () => _load(), child: Text(t('Повторить', 'Қайталау', 'Retry'))),
        ] else if (!_loading || _rows.isNotEmpty || _count > 0) ...[
          if (_count > 0) ...[
            Row(children: [
              const Icon(Icons.star_rounded, color: gold, size: 31), const SizedBox(width: 5),
              Text('${_average.toStringAsFixed(1)} / 5', style: const TextStyle(color: gold, fontSize: 23, fontWeight: FontWeight.bold)),
              const SizedBox(width: 10),
              Expanded(child: Text(t('Отзывов: $_count', 'Пікірлер: $_count', 'Reviews: $_count'), style: const TextStyle(color: Colors.white70))),
            ]),
          ] else Text(t('Пока нет отзывов. Будьте первым!', 'Әзірге пікір жоқ. Бірінші болып жазыңыз!', 'No reviews yet. Be the first!')),
          const SizedBox(height: 12),
          FilledButton.icon(onPressed: enabled ? () => _edit(t) : null,
              icon: Icon(_mine == null ? Icons.edit_note : Icons.edit_outlined),
              label: Text(_mine == null ? t('Оставить отзыв', 'Пікір қалдыру', 'Write a review') : t('Изменить свой отзыв', 'Пікірді өзгерту', 'Edit your review'))),
          if (_mine != null) _tile(_mine!, t, own: true),
          for (final row in _rows) if (row['user_id'] != uid) _tile(row, t),
          if (_more) TextButton(onPressed: enabled ? () => _load(append: true) : null,
              child: Text(t('Показать ещё', 'Тағы көрсету', 'Show more'))),
        ],
      ]),
    );
  }
}

class _Stars extends StatelessWidget {
  const _Stars({required this.rating});
  final int rating;
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
    for (var i = 1; i <= 5; i++) Icon(i <= rating ? Icons.star_rounded : Icons.star_border_rounded, color: gold, size: 20),
  ]);
}

class _ReviewDraft {
  const _ReviewDraft(this.rating, this.body);
  final int rating;
  final String body;
}

class _ReviewDialog extends StatefulWidget {
  const _ReviewDialog({required this.t, this.existing});
  final _Tr t;
  final Map<String, dynamic>? existing;
  @override
  State<_ReviewDialog> createState() => _ReviewDialogState();
}

class _ReviewDialogState extends State<_ReviewDialog> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _body;
  late int _rating;
  @override
  void initState() {
    super.initState();
    _body = TextEditingController(text: widget.existing?['body'] as String? ?? '');
    _rating = (widget.existing?['rating'] as num?)?.toInt() ?? 0;
  }
  @override
  void dispose() { _body.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    return AlertDialog(
      backgroundColor: panelBg,
      title: Text(widget.existing == null ? t('Оставить отзыв', 'Пікір қалдыру', 'Write a review') : t('Изменить отзыв', 'Пікірді өзгерту', 'Edit review')),
      content: SingleChildScrollView(child: Form(key: _form, child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(t('Ваша оценка', 'Сіздің бағаңыз', 'Your rating')),
        FittedBox(fit: BoxFit.scaleDown, child: Row(mainAxisSize: MainAxisSize.min, children: [
          for (var i = 1; i <= 5; i++) IconButton(
            tooltip: '$i / 5', onPressed: () => setState(() => _rating = i),
            icon: Icon(i <= _rating ? Icons.star_rounded : Icons.star_border_rounded, size: 32, color: gold)),
        ])),
        Text('$_rating / 5', style: const TextStyle(color: gold)),
        const SizedBox(height: 14),
        TextFormField(controller: _body, minLines: 3, maxLines: 5, maxLength: 1000,
          decoration: InputDecoration(labelText: t('Ваши впечатления', 'Әсерлеріңіз', 'Your impressions'), border: const OutlineInputBorder()),
          validator: (value) {
            final text = (value ?? '').trim();
            if (text.isEmpty) return t('Напишите отзыв', 'Пікір жазыңыз', 'Write a review');
            if (text.runes.length > 1000) return t('Не более 1000 символов', '1000 таңбадан аспауы керек', 'Maximum 1000 characters');
            return null;
          }),
        Text(t('Имя профиля и отзыв увидят другие пользователи.', 'Профиль атыңыз бен пікіріңізді басқа пайдаланушылар көреді.', 'Other users can see your profile name and review.'),
            style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ]))),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(t('Отмена', 'Бас тарту', 'Cancel'))),
        FilledButton(onPressed: _rating == 0 ? null : () {
          if (_form.currentState?.validate() != true) return;
          Navigator.pop(context, _ReviewDraft(_rating, _body.text.trim()));
        }, child: Text(t('Сохранить', 'Сақтау', 'Save'))),
      ],
    );
  }
}
