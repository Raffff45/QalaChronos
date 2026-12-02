import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/landmark.dart';
import '../state/app_scope.dart';
import '../core/app_theme.dart';

class VisitCheckIn extends StatefulWidget {
  const VisitCheckIn({super.key, required this.landmark});
  final Landmark landmark;
  @override
  State<VisitCheckIn> createState() => _VisitCheckInState();
}
class _VisitCheckInState extends State<VisitCheckIn> {
  bool _done = false, _busy = true, _error = false;
  SupabaseClient get _c => Supabase.instance.client;
  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    if (mounted) setState(() { _busy = true; _error = false; });
    try {
      final uid = _c.auth.currentUser!.id;
      final row = await _c.from('qala_visits').select('landmark_id').eq('user_id',uid).eq('landmark_id',widget.landmark.id).maybeSingle();
      if (mounted) setState(() => _done = row != null);
    } catch (_) { if (mounted) setState(() => _error = true); }
    finally { if (mounted) setState(() => _busy = false); }
  }
  Future<void> _visit() async {
    final t = AppScope.read(context).t;
    setState(() => _busy = true);
    String? message;
    try {
      final uid = _c.auth.currentUser!.id;
      if (!await Geolocator.isLocationServiceEnabled()) throw StateError('GPS disabled');
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
      if (permission != LocationPermission.always && permission != LocationPermission.whileInUse) throw StateError('Permission denied');
      final p = await Geolocator.getCurrentPosition(locationSettings: const LocationSettings(accuracy: LocationAccuracy.high,timeLimit: Duration(seconds: 25)));
      if (!mounted || _c.auth.currentUser?.id != uid) return;
      if (p.isMocked || p.accuracy > 100 || Geolocator.distanceBetween(p.latitude,p.longitude,widget.landmark.lat,widget.landmark.lng)>200) {
        message = t('Подойдите ближе (до 200 м) и включите точную геолокацию.','200 м-ге дейін жақындап, нақты геолокацияны қосыңыз.','Get within 200 m and enable precise location.');
      } else {
        await _c.rpc('qala_check_in',params:{'p_landmark_id':widget.landmark.id,'p_lat':p.latitude,'p_lng':p.longitude,'p_accuracy':p.accuracy});
        if (!mounted || _c.auth.currentUser?.id != uid) return;
        AppScope.read(context).markSeen(widget.landmark.id);
        setState(() => _done = true);
        message = t('Посещение засчитано! +1 уровень','Сапар тіркелді! +1 деңгей','Visit recorded! +1 level');
      }
    } catch (_) { message = t('Не удалось отметиться. Проверьте GPS, разрешения и интернет.','Белгілеу мүмкін болмады. GPS, рұқсаттар мен интернетті тексеріңіз.','Check-in failed. Check GPS, permissions and connection.'); }
    finally { if (mounted) { setState(() => _busy = false); if (message != null) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(message))); } }
  }
  @override
  Widget build(BuildContext context) {
    final t = AppScope.of(context).t;
    return Card(color:panelBg,child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      Text(t('Паспорт путешественника','Саяхатшы паспорты','Traveler passport'),style:const TextStyle(color:gold,fontWeight:FontWeight.bold)),
      const SizedBox(height:8),
      Text(t('Отметьте визит рядом с объектом. Координаты используются для проверки расстояния.','Нысан жанында сапарды белгілеңіз. Координаттар қашықтықты тексеруге қолданылады.','Check in near the landmark. Coordinates are used to check distance.')),
      FilledButton.icon(onPressed:_busy||_done?null:(_error?_load:_visit),icon:Icon(_done?Icons.verified:Icons.location_on),label:Text(_busy?t('Проверка…','Тексеру…','Checking…'):_done?t('Посещение засчитано','Сапар тіркелді','Visit recorded'):_error?t('Повторить загрузку','Қайта жүктеу','Retry') : t('Я на месте','Мен осындамын','I am here'))),
    ])));
  }
}
