import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../data/landmark.dart';
import '../data/landmarks.dart';
import '../state/app_scope.dart';
import '../widgets/compare_clip.dart';
import '../widgets/historical_gallery.dart';

class TimeMachineScreen extends StatefulWidget {
  const TimeMachineScreen({super.key, this.landmark});
  final Landmark? landmark;

  @override
  State<TimeMachineScreen> createState() => _TimeMachineScreenState();
}

class _TimeMachineScreenState extends State<TimeMachineScreen> {
  late Landmark _landmark;
  int _index = 0;
  double _split = .5;
  bool _compare = false;
  bool _gallery = false;

  @override
  void initState() {
    super.initState();
    _landmark = widget.landmark ?? landmarks.first;
  }

  void _select(Landmark landmark) {
    setState(() {
      _landmark = landmark;
      _index = 0;
      _split = .5;
      _compare = false;
      _gallery = false;
    });
  }

  static const _sepia = ColorFilter.matrix(<double>[
    .393, .769, .189, 0, 0,
    .349, .686, .168, 0, 0,
    .272, .534, .131, 0, 0,
    0, 0, 0, 1, 0,
  ]);

  Widget _image(String path, {BoxFit fit = BoxFit.cover}) => Image.asset(
    path, fit: fit, width: double.infinity, height: double.infinity,
    errorBuilder: (_, __, ___) => const ColoredBox(
      color: panelBg, child: Center(child: Icon(Icons.broken_image_outlined, color: gold, size: 40)),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final t = state.t;
    final lang = state.lang;
    final events = _landmark.events;
    final now = _index == events.length;
    final year = now ? t('Сегодня', 'Бүгін', 'Today') : events[_index].year;
    final eventText = now ? _landmark.description(lang) : events[_index].text(lang);
    final cathedral = _landmark.id == 'cathedral';
    final years = [...events.map((e) => e.year), t('Сегодня', 'Бүгін', 'Today')];

    return Scaffold(
      appBar: AppBar(title: Text(t('Машина времени', 'Уақыт машинасы', 'Time machine'))),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              children: [
                if (widget.landmark == null) ...[
                  DropdownButtonFormField<Landmark>(
                    value: _landmark,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: t('Выберите объект', 'Нысанды таңдаңыз', 'Choose a landmark'),
                      border: const OutlineInputBorder(),
                    ),
                    items: [for (final l in landmarks) DropdownMenuItem(
                      value: l, child: Text(l.name(lang), overflow: TextOverflow.ellipsis),
                    )],
                    onChanged: (value) { if (value != null) _select(value); },
                  ),
                  const SizedBox(height: 18),
                ],
                Text(_landmark.name(lang), style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: gold)),
                const SizedBox(height: 6),
                Text(t('Год здания: ${_landmark.year}', 'Ғимараттың жылы: ${_landmark.year}', 'Building year: ${_landmark.year}'),
                    style: const TextStyle(color: Colors.white70)),
                const SizedBox(height: 18),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  ChoiceChip(label: Text(t('Хроника', 'Шежіре', 'Timeline')), selected: !_compare && !_gallery,
                    onSelected: (_) => setState(() { _compare = false; _gallery = false; })),
                  ChoiceChip(label: Text(t('Сравнение', 'Салыстыру', 'Compare')), selected: _compare && !_gallery,
                    onSelected: (_) => setState(() { _compare = true; _gallery = false; })),
                  ChoiceChip(label: Text(t('Фотоархив', 'Фото мұрағат', 'Photo archive')), selected: _gallery,
                    onSelected: (_) => setState(() { _gallery = true; _compare = false; })),
                ]),
                const SizedBox(height: 16),
                if (_gallery) ...[
                  HistoricalGallery(landmarkId: _landmark.id),
                ] else if (!_compare) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: SizedBox(height: 310, child: Stack(fit: StackFit.expand, children: [
                      _image(_landmark.background),
                      const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
                        begin: Alignment.topCenter, end: Alignment.bottomCenter,
                        colors: [Colors.black54, Colors.transparent, Colors.black87],
                      ))),
                      Positioned(left: 16, top: 16, right: 16, child: Text(
                        t('Иллюстрация объекта', 'Нысанның иллюстрациясы', 'Landmark illustration'),
                        style: const TextStyle(color: Colors.white, fontSize: 12),
                      )),
                      Positioned(left: 18, bottom: 18, right: 18, child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 350),
                        child: Align(key: ValueKey(year), alignment: Alignment.centerLeft,
                          child: Text(year, style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: gold))),
                      )),
                    ])),
                  ),
                  const SizedBox(height: 10),
                  Text(t('Изображение не является снимком выбранного года.', 'Кескін таңдалған жылы түсірілген сурет емес.', 'The image is not a photograph from the selected year.'),
                    style: const TextStyle(color: Colors.white60, fontSize: 12)),
                  const SizedBox(height: 16),
                  Text(t('Выберите эпоху', 'Дәуірді таңдаңыз', 'Choose an era'), style: const TextStyle(color: gold, fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    for (int i = 0; i < years.length; i++)
                      ChoiceChip(label: Text(years[i]), selected: _index == i,
                        onSelected: (_) => setState(() => _index = i)),
                  ]),
                  if (events.isNotEmpty) Slider(
                    value: _index.toDouble(), min: 0, max: events.length.toDouble(),
                    divisions: events.length, label: year,
                    onChanged: (v) => setState(() => _index = v.round()),
                  ),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: Container(
                      key: ValueKey('${_landmark.id}:$_index:$lang'), width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(color: panelBg, borderRadius: BorderRadius.circular(20), border: Border.all(color: gold.withValues(alpha: .35))),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(year, style: const TextStyle(color: gold, fontSize: 24, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 10),
                        Text(eventText, style: const TextStyle(fontSize: 16, height: 1.5)),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    IconButton(tooltip: t('Назад', 'Артқа', 'Previous'), icon: const Icon(Icons.arrow_back, color: gold),
                      onPressed: _index == 0 ? null : () => setState(() => _index--)),
                    Text('${_index + 1} / ${years.length}'),
                    IconButton(tooltip: t('Далее', 'Келесі', 'Next'), icon: const Icon(Icons.arrow_forward, color: gold),
                      onPressed: now ? null : () => setState(() => _index++)),
                  ]),
                ] else ...[
                  Text(cathedral ? t('Иллюстративное сравнение', 'Көрнекі салыстыру', 'Illustrative comparison') :
                    t('Ретро-фильтр и цвет', 'Ретро-сүзгі және түс', 'Retro filter and colour'),
                    style: const TextStyle(fontSize: 18, color: gold, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  ClipRRect(borderRadius: BorderRadius.circular(20), child: LayoutBuilder(builder: (context, box) {
                    final width = box.maxWidth;
                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onHorizontalDragUpdate: (details) => setState(() => _split = (details.localPosition.dx / width).clamp(0.0, 1.0).toDouble()),
                      onTapDown: (details) => setState(() => _split = (details.localPosition.dx / width).clamp(0.0, 1.0).toDouble()),
                      child: SizedBox(height: 340, child: Stack(fit: StackFit.expand, children: [
                        _image(cathedral ? 'assets/present.jpg' : _landmark.background, fit: cathedral ? BoxFit.fill : BoxFit.cover),
                        ClipRect(clipper: CompareClipper(_split), child: cathedral
                          ? _image('assets/past.jpg', fit: BoxFit.fill)
                          : ColorFiltered(colorFilter: _sepia, child: _image(_landmark.background))),
                        Positioned(left: width * _split - 1, top: 0, bottom: 0, child: Container(width: 2, color: gold)),
                        Positioned(left: (width * _split - 20).clamp(0.0, width > 40 ? width - 40 : 0.0).toDouble(), top: 150,
                          child: const CircleAvatar(radius: 20, backgroundColor: gold, child: Icon(Icons.compare_arrows, color: darkBg))),
                      ])),
                    );
                  })),
                  Slider(value: _split, onChanged: (v) => setState(() => _split = v)),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Flexible(child: Text(cathedral ? t('Реконструкция', 'Реконструкция', 'Reconstruction') : t('Ретро-фильтр', 'Ретро-сүзгі', 'Retro filter'))),
                    Flexible(child: Text(t('Цветной вид', 'Түрлі түсті көрініс', 'Colour view'), textAlign: TextAlign.right)),
                  ]),
                  const SizedBox(height: 12),
                  Text(cathedral ? t('Иллюстративная реконструкция, не архивные снимки.', 'Көрнекі реконструкция, мұрағат суреттері емес.', 'Illustrative reconstruction, not archival photographs.') :
                    t('Ретро-фильтр изменяет цвет одной иллюстрации. Он не показывает реальный исторический вид здания.', 'Ретро-сүзгі бір иллюстрацияның түсін өзгертеді. Ол ғимараттың нақты тарихи көрінісін көрсетпейді.', 'The retro filter changes the colour of one illustration. It does not show the actual historical appearance.'),
                    style: const TextStyle(color: Colors.white70, height: 1.4)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
