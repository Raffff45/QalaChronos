import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/app_theme.dart';
import '../../core/routes.dart';
import '../../data/landmark.dart';
import '../../data/landmarks.dart';
import '../../state/app_scope.dart';
import '../../services/route_service.dart';
import '../../widgets/landmark_avatar.dart';

/// Карта Алматы с метками архитектурных объектов, положением пользователя
/// и подсказкой, если плитки карты не загрузились (нет интернета).
/// [showTitle] = false, когда экран открыт отдельно и заголовок уже есть в AppBar.
class MapTab extends StatefulWidget {
  const MapTab({super.key, this.showTitle = true, this.routeStops = const []});

  final bool showTitle;
  final List<Landmark> routeStops;

  @override
  State<MapTab> createState() => _MapTabState();
}

class _MapTabState extends State<MapTab> {
  static const _almatyCenter = LatLng(43.2567, 76.9286);
  static const _focusZoom = 15.0;
  static const _maxContentWidth = 480.0;

  // Должен совпадать с applicationId приложения: OSM просит указывать его в запросах.
  static const _userAgent = 'kz.qalachronos.app';

  static final _points = [for (final l in landmarks) LatLng(l.lat, l.lng)];

  final _controller = MapController();
  String? _selectedId = landmarks.isEmpty ? null : landmarks.first.id;
  List<Landmark> _tourStops = const [];
  RouteMode _mode = RouteMode.walking;
  RoadRoute? _route;
  bool _routing = false;
  int _routeEpoch = 0;

  @override
  void initState() {
    super.initState();
    _tourStops = List.unmodifiable(widget.routeStops);
    if (_tourStops.isNotEmpty) _selectedId = _tourStops.last.id;
  }

  void _clearRoute() {
    _routeEpoch++;
    _route = null;
    _routing = false;
  }

  void _changeMode(RouteMode mode) {
    if (_mode == mode) return;
    setState(() {
      _mode = mode;
      _clearRoute();
    });
  }

  Future<void> _buildRoute() async {
    final selected = _selected;
    if (selected == null || _locating || _routing) return;
    final stops = _tourStops.isEmpty ? [selected] : _tourStops;
    final mode = _mode;
    final epoch = ++_routeEpoch;
    final t = AppScope.read(context).t;
    setState(() {
      _route = null;
      _routing = true;
    });
    try {
      final origin = await _goToMe(center: false);
      if (!mounted || epoch != _routeEpoch || origin == null) return;
      final route = await RouteService.build(
        origin: origin,
        stops: [for (final l in stops) LatLng(l.lat, l.lng)],
        mode: mode,
      );
      if (!mounted || epoch != _routeEpoch) return;
      setState(() => _route = route);
      final height = context.size?.height ?? 600.0;
      final bottomPadding = (height * 0.42).clamp(60.0, 280.0).toDouble();
      _controller.fitCamera(CameraFit.coordinates(
        coordinates: [origin, ...route.points, for (final l in stops) LatLng(l.lat, l.lng)],
        padding: EdgeInsets.fromLTRB(32, 65, 32, bottomPadding),
        maxZoom: 17,
      ));
    } catch (_) {
      if (!mounted || epoch != _routeEpoch) return;
      _toast(t(
        'Не удалось построить маршрут. Проверьте интернет или выберите другой способ передвижения.',
        'Маршрут құру мүмкін болмады. Интернетті тексеріңіз немесе басқа қозғалыс тәсілін таңдаңыз.',
        'Could not build a route. Check the internet or try another travel mode.',
      ));
    } finally {
      if (mounted && epoch == _routeEpoch) setState(() => _routing = false);
    }
  }

  // Геолокация пользователя
  LatLng? _me;
  StreamSubscription<Position>? _posSub;
  bool _locating = false;

  // Загрузка плиток карты
  bool _tilesFailed = false;
  int _tileEpoch = 0;

  @override
  void dispose() {
    _posSub?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Landmark? get _selected {
    for (final l in landmarks) {
      if (l.id == _selectedId) return l;
    }
    return null;
  }

  void _select(Landmark l) {
    setState(() {
      _selectedId = l.id;
      _tourStops = const [];
      _clearRoute();
    });
    _moveTo(LatLng(l.lat, l.lng));
  }

  void _moveTo(LatLng point) {
    final zoom = _controller.camera.zoom;
    _controller.move(point, zoom < _focusZoom ? _focusZoom : zoom);
  }

  void _retryTiles() {
    setState(() {
      _tilesFailed = false;
      _tileEpoch++; // новый ключ слоя плиток = повторная загрузка
    });
  }

  void _toast(String text, {String? actionLabel, Future<bool> Function()? action}) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(text),
        action: (actionLabel != null && action != null)
            ? SnackBarAction(label: actionLabel, onPressed: () => action())
            : null,
      ),
    );
  }

  /// Определяет положение пользователя, ставит на карту синюю точку
  /// и дальше обновляет её, пока открыта карта.
  Future<LatLng?> _goToMe({bool center = true}) async {
    if (_locating || !mounted) return null;
    final t = AppScope.read(context).t;
    setState(() => _locating = true);
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        _toast(
          t(
            'Включите геолокацию на телефоне.',
            'Телефондағы геолокацияны қосыңыз.',
            'Turn on location services on your phone.',
          ),
          actionLabel: t('Настройки', 'Баптаулар', 'Settings'),
          action: Geolocator.openLocationSettings,
        );
        return null;
      }

      if (!mounted) return null;
      var permission = await Geolocator.checkPermission();
      if (!mounted) return null;
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        _toast(t(
          'Нет доступа к геолокации.',
          'Геолокацияға рұқсат жоқ.',
          'Location permission was denied.',
        ));
        return null;
      }
      if (permission == LocationPermission.deniedForever) {
        _toast(
          t(
            'Разрешите геолокацию в настройках приложения.',
            'Қолданба баптауларында геолокацияға рұқсат беріңіз.',
            'Allow location in the app settings.',
          ),
          actionLabel: t('Настройки', 'Баптаулар', 'Settings'),
          action: Geolocator.openAppSettings,
        );
        return null;
      }

      if (!mounted) return null;
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
      if (!mounted) return null;
      final me = LatLng(pos.latitude, pos.longitude);
      setState(() => _me = me);
      if (center) _moveTo(me);
      _startStream();
      return me;
    } on TimeoutException {
      _toast(t(
        'Не удалось определить местоположение. Выйдите на открытое место и повторите.',
        'Орналасқан жерді анықтау мүмкін болмады. Ашық жерге шығып, қайталаңыз.',
        'Could not get your location. Try again outdoors.',
      ));
      return null;
    } catch (_) {
      _toast(t(
        'Не удалось определить местоположение.',
        'Орналасқан жерді анықтау мүмкін болмады.',
        'Could not get your location.',
      ));
      return null;
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  void _startStream() {
    _posSub?.cancel();
    _posSub = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 15, // обновлять, когда сдвинулись минимум на 15 м
      ),
    ).listen(
      (p) {
        if (mounted) setState(() => _me = LatLng(p.latitude, p.longitude));
      },
      onError: (_) {},
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final t = state.t;
    final selected = _selected;
    final topInset = MediaQuery.paddingOf(context).top;

    return Stack(
      children: [
        Positioned.fill(
          child: FlutterMap(
            mapController: _controller,
            options: MapOptions(
              initialCenter: _almatyCenter,
              initialZoom: 13,
              // Если объектов несколько, сразу показываем их все
              initialCameraFit: _points.length > 1
                  ? CameraFit.coordinates(
                      coordinates: _points,
                      padding: const EdgeInsets.fromLTRB(64, 120, 64, 180),
                      maxZoom: 16,
                    )
                  : null,
              minZoom: 10,
              maxZoom: 18,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
              ),
            ),
            children: [
              TileLayer(
                key: ValueKey(_tileEpoch),
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: _userAgent,
                errorTileCallback: (tile, error, stackTrace) {
                  if (_tilesFailed) return;
                  // setState нельзя вызывать прямо во время построения кадра
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted && !_tilesFailed) {
                      setState(() => _tilesFailed = true);
                    }
                  });
                },
              ),
              if (_route != null)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: _route!.points,
                      color: const Color(0xFF247BEE),
                      strokeWidth: 6,
                      borderStrokeWidth: 2,
                      borderColor: Colors.white,
                    ),
                  ],
                ),
              if (_me != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _me!,
                      width: 26,
                      height: 26,
                      child: const _MeDot(),
                    ),
                  ],
                ),
              MarkerLayer(
                markers: [
                  for (final l in landmarks)
                    Marker(
                      point: LatLng(l.lat, l.lng),
                      width: 56,
                      height: 84,
                      // низ метки (остриё) стоит ровно на координате
                      alignment: Alignment.topCenter,
                      child: _Pin(
                        landmark: l,
                        selected: l.id == _selectedId,
                        onTap: () => _select(l),
                      ),
                    ),
                ],
              ),
              RichAttributionWidget(
                alignment: AttributionAlignment.bottomRight,
                attributions: [
                  if (_route != null)
                    TextSourceAttribution(
                      'Valhalla / FOSSGIS',
                      onTap: () => launchUrl(
                        Uri.parse('https://valhalla.openstreetmap.de'),
                        mode: LaunchMode.externalApplication,
                      ),
                    ),
                  TextSourceAttribution(
                    'OpenStreetMap contributors',
                    onTap: () => launchUrl(
                      Uri.parse('https://www.openstreetmap.org/copyright'),
                      mode: LaunchMode.externalApplication,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        if (widget.showTitle)
          Positioned(
            top: topInset + 12,
            left: 16,
            child: _TitlePill(t('Карта Алматы', 'Алматы картасы', 'Almaty map')),
          ),

        // Нет интернета / плитки не загрузились
        if (_tilesFailed)
          Positioned(
            top: topInset + 70,
            left: 16,
            right: 16,
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _maxContentWidth),
                child: _OfflineBanner(
                  text: t(
                    'Карта не загрузилась. Проверьте интернет.',
                    'Карта жүктелмеді. Интернетті тексеріңіз.',
                    'Map failed to load. Check your internet connection.',
                  ),
                  retryLabel: t('Повторить', 'Қайталау', 'Retry'),
                  onRetry: _retryTiles,
                ),
              ),
            ),
          ),

        // Кнопка «Где я»
        Positioned(
          right: 16,
          top: topInset + 12,
          child: _RoundButton(
            icon: Icons.my_location,
            loading: _locating || _routing,
            onTap: () { if (!_routing) _goToMe(); },
          ),
        ),

        // Карточка выбранного объекта
        if (selected != null)
          Positioned(
            left: 16,
            right: 16,
            bottom: 36,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _maxContentWidth),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _SelectedCard(
                      landmark: selected,
                      lang: state.lang,
                      onTap: () => openLandmark(context, selected),
                    ),
                    const SizedBox(height: 8),
                    Material(
                      color: darkBg.withValues(alpha: 0.96),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                        side: BorderSide(color: gold.withValues(alpha: 0.45)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (_tourStops.isNotEmpty)
                              Text(t(
                                'Остановок: ${_tourStops.length}',
                                'Экскурсия: ${_tourStops.length} аялдама',
                                'Tour: ${_tourStops.length} stops',
                              ), style: const TextStyle(color: gold)),
                            Row(children: [
                              Expanded(child: ChoiceChip(
                                label: Text(t('Пешком', 'Жаяу', 'Walk')),
                                avatar: const Icon(Icons.directions_walk, size: 18),
                                selected: _mode == RouteMode.walking,
                                onSelected: _routing ? null : (_) => _changeMode(RouteMode.walking),
                              )),
                              const SizedBox(width: 8),
                              Expanded(child: ChoiceChip(
                                label: Text(t('На авто', 'Көлікпен', 'Drive')),
                                avatar: const Icon(Icons.directions_car, size: 18),
                                selected: _mode == RouteMode.driving,
                                onSelected: _routing ? null : (_) => _changeMode(RouteMode.driving),
                              )),
                            ]),
                            if (_route != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                t('Расстояние и время: ', 'Қашықтық пен уақыт: ', 'Distance and time: ') +
                                '${_route!.km.toStringAsFixed(1)} ${t('км', 'км', 'km')} · ~${(_route!.seconds / 60).ceil()} ${t('мин', 'мин', 'min')}',
                                style: const TextStyle(color: gold, fontWeight: FontWeight.w600),
                              ),
                            ],
                            const SizedBox(height: 4),
                            Row(children: [
                              Expanded(child: FilledButton.icon(
                                style: FilledButton.styleFrom(backgroundColor: gold, foregroundColor: darkBg),
                                onPressed: _routing || _locating ? null : _buildRoute,
                                icon: _routing
                                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                                    : const Icon(Icons.route_outlined),
                                label: Text(_routing
                                    ? t('Расчёт…', 'Есептелуде…', 'Calculating…')
                                    : _route == null
                                        ? t('Построить маршрут', 'Маршрут құру', 'Build route')
                                        : t('Перестроить', 'Қайта құру', 'Recalculate')),
                              )),
                              if (_route != null || _routing)
                                IconButton(
                                  tooltip: t('Убрать маршрут', 'Маршрутты өшіру', 'Clear route'),
                                  onPressed: () => setState(_clearRoute),
                                  icon: const Icon(Icons.close, color: gold),
                                ),
                            ]),
                            Text(t(
                              'Для расчёта GPS-координаты передаются Valhalla.',
                              'Есептеу үшін GPS координаттары Valhalla қызметіне жіберіледі.',
                              'GPS coordinates are sent to Valhalla for routing.',
                            ), style: TextStyle(fontSize: 10, color: Colors.white.withValues(alpha: 0.65))),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Метка на карте: круглое фото в золотой рамке с «остриём» вниз.
class _Pin extends StatelessWidget {
  const _Pin({
    required this.landmark,
    required this.selected,
    required this.onTap,
  });

  final Landmark landmark;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedScale(
        scale: selected ? 1.2 : 1,
        alignment: Alignment.bottomCenter,
        duration: const Duration(milliseconds: 200),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: darkBg,
                border: Border.all(color: gold, width: selected ? 3 : 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.35),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: ClipOval(
                // небольшое увеличение прячет синюю кайму самой аватарки
                child: Transform.scale(
                  scale: 1.12,
                  child: Image.asset(
                    landmark.avatar,
                    fit: BoxFit.cover,
                    cacheWidth: 156,
                  ),
                ),
              ),
            ),
            Transform.translate(
              offset: const Offset(0, -9),
              child: const Icon(Icons.arrow_drop_down, size: 28, color: gold),
            ),
          ],
        ),
      ),
    );
  }
}

class _TitlePill extends StatelessWidget {
  const _TitlePill(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: darkBg.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: gold.withValues(alpha: 0.45), width: 1.2),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: gold,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _SelectedCard extends StatelessWidget {
  const _SelectedCard({
    required this.landmark,
    required this.lang,
    required this.onTap,
  });

  final Landmark landmark;
  final int lang;
  final VoidCallback onTap;

  static const _radius = 22.0;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1B382F), Color(0xFF112720)],
          ),
          borderRadius: BorderRadius.circular(_radius),
          border: Border.all(color: gold.withValues(alpha: 0.45), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.4),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(_radius),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                LandmarkAvatar(landmark, size: 64),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        landmark.name(lang),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFFF2E3BD),
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        landmark.year,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.7),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: gold),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
/// Синяя точка «вы здесь».
class _MeDot extends StatelessWidget {
  const _MeDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFF2F80ED),
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2F80ED).withValues(alpha: 0.4),
            blurRadius: 10,
            spreadRadius: 3,
          ),
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.onTap,
    this.loading = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: darkBg.withValues(alpha: 0.92),
      elevation: 3,
      shape: CircleBorder(
        side: BorderSide(color: gold.withValues(alpha: 0.45), width: 1.2),
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: loading ? null : onTap,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: loading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: gold),
                  )
                : Icon(icon, color: gold),
          ),
        ),
      ),
    );
  }
}

class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner({
    required this.text,
    required this.retryLabel,
    required this.onRetry,
  });

  final String text;
  final String retryLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
      decoration: BoxDecoration(
        color: darkBg.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: gold.withValues(alpha: 0.45), width: 1.2),
      ),
      child: Row(
        children: [
          const Icon(Icons.wifi_off, color: gold, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: Colors.white, fontSize: 13),
            ),
          ),
          TextButton(onPressed: onRetry, child: Text(retryLabel)),
        ],
      ),
    );
  }
}