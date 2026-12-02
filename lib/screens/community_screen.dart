import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/app_theme.dart';
import '../data/landmarks.dart';
import '../state/app_scope.dart';
import '../widgets/reward_gallery.dart';

typedef Tr = String Function(String,String,String);
class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});
  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}
class _CommunityScreenState extends State<CommunityScreen> {
  SupabaseClient get _c => Supabase.instance.client;
  Map<String,dynamic>? _progress;
  List<Map<String,dynamic>> _places = [], _people = [];
  String _sort = 'visits';
  bool _loading = true, _error = false;
  int _generation = 0;
  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final generation = ++_generation;
    setState(() { _loading=true; _error=false; });
    try {
      final uid = _c.auth.currentUser!.id;
      final p = await _c.rpc('qala_progress');
      final places = await _c.rpc('qala_top_places');
      final people = await _c.rpc('qala_top_people',params:{'p_sort': _sort=='rating'?'points':_sort});
      if (!mounted || generation!=_generation || _c.auth.currentUser?.id!=uid) return;
      setState(() {
        _progress=Map<String,dynamic>.from(p as Map);
        _places=List<Map<String,dynamic>>.from(places as List);
        _people=List<Map<String,dynamic>>.from(people as List);
        _places.sort((a,b) { final k=_sort=='points'?'visits':_sort; final cmp=(b[k] as num).compareTo(a[k] as num); return cmp==0?(a['landmark_id'] as String).compareTo(b['landmark_id'] as String):cmp; });
      });
    } catch (e) { debugPrint('Community load: ${e.runtimeType}'); if (mounted && generation==_generation) setState(()=>_error=true); }
    finally { if (mounted && generation==_generation) setState(()=>_loading=false); }
  }
  Widget _panel(List<Widget> children) => Container(margin:const EdgeInsets.only(bottom:16),padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:panelBg,borderRadius:BorderRadius.circular(22),border:Border.all(color:gold.withValues(alpha:.3))),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:children));
  Widget _heading(String text) => Text(text,style:const TextStyle(color:gold,fontSize:21,fontWeight:FontWeight.w800));
  Widget _achievement(String name,String details,bool unlocked) => ListTile(contentPadding:EdgeInsets.zero,leading:CircleAvatar(backgroundColor:darkBg,child:Icon(unlocked?Icons.emoji_events:Icons.lock_outline,color:unlocked?gold:Colors.white38)),title:Text(name),subtitle:Text(details),trailing:unlocked?const Icon(Icons.check_circle,color:gold):null);
  @override
  Widget build(BuildContext context) {
    final app=AppScope.of(context), t=app.t;
    final p=_progress;
    return Scaffold(appBar:AppBar(title:Text(t('Паспорт путешественника','Саяхатшы паспорты','Traveler passport')),actions:[IconButton(onPressed:_loading?null:_load,icon:const Icon(Icons.refresh))]),body:
      _loading ? const Center(child:CircularProgressIndicator()) : _error||p==null ? Center(child:Padding(padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[Text(t('Не удалось загрузить данные. Проверьте интернет и SQL-настройку.','Деректер жүктелмеді. Интернет пен SQL баптауын тексеріңіз.','Could not load data. Check your connection and SQL setup.')),TextButton(onPressed:_load,child:Text(t('Повторить','Қайталау','Retry')))]))) :
      RefreshIndicator(onRefresh:_load,child:ListView(physics:const AlwaysScrollableScrollPhysics(),padding:const EdgeInsets.all(16),children:[
        _panel([
          const Icon(Icons.workspace_premium,color:gold,size:68),
          Text('${t('Уровень','Деңгей','Level')} ${p['visits']} / 10',textAlign:TextAlign.center,style:const TextStyle(color:gold,fontSize:30,fontWeight:FontWeight.bold)),
          const SizedBox(height:12),LinearProgressIndicator(value:(p['visits'] as num)/10,minHeight:9,borderRadius:BorderRadius.circular(10)),
          const SizedBox(height:10),Text(t('Посещено: ${p['visits']}/10 • Отзывы: ${p['reviews']}/10','Сапар: ${p['visits']}/10 • Пікір: ${p['reviews']}/10','Visits: ${p['visits']}/10 • Reviews: ${p['reviews']}/10'),textAlign:TextAlign.center),
          Text(t('Отзывы с фото на посещённых объектах: ${p['photos']}/10','Барған нысандардағы фотопікірлер: ${p['photos']}/10','Photo reviews at visited sites: ${p['photos']}/10'),textAlign:TextAlign.center),
          const SizedBox(height:14),
          for(final l in landmarks) ListTile(dense:true,contentPadding:EdgeInsets.zero,leading:Icon((p['visited_ids'] as List).contains(l.id)?Icons.check_circle:Icons.radio_button_unchecked,color:gold),title:Text(l.name(app.lang))),
          FilledButton.icon(onPressed:(p['visits'] as num)<10?null:() async {await Navigator.push(context,MaterialPageRoute(builder:(_)=>const RewardsScreen())); if(mounted) _load();},icon:Icon((p['visits'] as num)<10?Icons.lock:Icons.card_giftcard),label:Text((p['visits'] as num)<10?t('Награды · доступно на уровне 10','Сыйлықтар · 10-деңгейде','Rewards · unlock at level 10'):t('Открыть награды','Сыйлықтарды ашу','Open rewards'))),
        ]),
        _panel([_heading(t('Достижения','Жетістіктер','Achievements')),
          _achievement(t('Первый шаг','Алғашқы қадам','First step'),'1/10',p['visits']>=1),
          _achievement(t('Исследователь','Зерттеуші','Explorer'),'3/10',p['visits']>=3),
          _achievement(t('Знаток города','Қала білгірі','City expert'),'5/10',p['visits']>=5),
          _achievement(t('Хранитель истории','Тарих сақшысы','Heritage keeper'),'10/10',p['visits']==10),
          _achievement(t('Первый отзыв','Алғашқы пікір','First review'),t('1 отзыв','1 пікір','1 review'),p['reviews']>=1),
          _achievement(t('Фотолетопись','Фотошежіре','Photo chronicle'),t('5 отзывов с фото','5 фотопікір','5 photo reviews'),p['photos']>=5),
          _achievement(t('Легенда QalaChronos','QalaChronos аңызы','QalaChronos legend'),t('10 посещений + 10 фотоотзывов','10 сапар + 10 фотопікір','10 visits + 10 photo reviews'),p['visits']==10&&p['photos']==10),
        ]),
        _panel([
          _heading(t('Награды путешественника','Саяхатшы сыйлықтары','Traveler rewards')),
          const SizedBox(height:8),
          Text(t('Достигните 10 уровня, оставьте 10 отзывов с фото и выберите один фирменный подарок.','10-деңгейге жетіп, 10 фотопікір қалдырыңыз және бір фирмалық сыйлық таңдаңыз.','Reach level 10, write 10 photo reviews and choose one branded gift.')),
          const SizedBox(height:12),
          RewardGallery(t:t),
          const SizedBox(height:14),
          Text(t('Уровень: ${p['visits']}/10 · Фотоотзывы: ${p['photos']}/10','Деңгей: ${p['visits']}/10 · Фотопікір: ${p['photos']}/10','Level: ${p['visits']}/10 · Photo reviews: ${p['photos']}/10'),style:const TextStyle(color:gold,fontWeight:FontWeight.w600)),
          const SizedBox(height:8),
          FilledButton.icon(
            onPressed:(p['visits'] as num)<10?null:() async {await Navigator.push(context,MaterialPageRoute(builder:(_)=>const RewardsScreen())); if(mounted) _load();},
            icon:Icon((p['visits'] as num)<10?Icons.lock_outline:Icons.card_giftcard),
            label:Text((p['visits'] as num)<10?t('Откроется на 10 уровне','10-деңгейде ашылады','Unlocks at level 10'):t('Выбрать подарок','Сыйлық таңдау','Choose a gift')),
          ),
          const SizedBox(height:6),
          Text(t('Изображения — концепты. Выдача после проверки заявки и при наличии подарков.','Суреттер — көрнекі үлгілер. Сыйлық өтінім тексерілгеннен кейін және қолжетімді болса беріледі.','Concept images. Rewards require approval and availability.'),style:Theme.of(context).textTheme.bodySmall),
        ]),
        _panel([_heading(t('Рейтинг сообщества','Қауымдастық рейтингі','Community ranking')),
          const SizedBox(height:10),Text(t('Имя профиля и активность видны другим участникам.','Профиль аты мен белсенділік басқа қатысушыларға көрінеді.','Your display name and activity are visible to other members.')),
          Wrap(spacing:8,children:[for(final e in {'visits':t('Посещения','Сапарлар','Visits'),'reviews':t('Отзывы','Пікірлер','Reviews'),'rating':t('Оценки мест','Нысан бағасы','Place ratings'),'points':t('Очки','Ұпайлар','Points')}.entries) ChoiceChip(label:Text(e.value),selected:_sort==e.key,onSelected:(v){if(v){setState(()=>_sort=e.key);_load();}})]),
          const SizedBox(height:12),_heading(t('Популярные места','Танымал орындар','Popular places')),
          for(var i=0;i<_places.length;i++) ListTile(contentPadding:EdgeInsets.zero,leading:Text('${i+1}',style:const TextStyle(color:gold,fontSize:18)),title:Text(landmarks.firstWhere((l)=>l.id==_places[i]['landmark_id']).name(app.lang)),subtitle:Text(t('Визиты: ${_places[i]['visits']} · Отзывы: ${_places[i]['reviews']}','Сапар: ${_places[i]['visits']} · Пікір: ${_places[i]['reviews']}','Visits: ${_places[i]['visits']} · Reviews: ${_places[i]['reviews']}')),trailing:Text(_places[i]['reviews']==0?'—':'★ ${_places[i]['rating']}',style:const TextStyle(color:gold))),
          const Divider(),_heading(t('Топ путешественников','Үздік саяхатшылар','Top travelers')),
          Text(t('10 очков за визит, 5 за отзыв, ещё 3 за фото.','Сапарға 10, пікірге 5, фотоға қосымша 3 ұпай.','10 points per visit, 5 per review, 3 extra for a photo.')),
          if(_people.isEmpty) Text(t('Пока нет участников','Қатысушылар әлі жоқ','No participants yet')),
          for(var i=0;i<_people.length;i++) ListTile(contentPadding:EdgeInsets.zero,leading:Text('${i+1}',style:const TextStyle(color:gold,fontSize:18)),title:Text('${(_people[i]['display_name'] as String).isEmpty?t('Путешественник','Саяхатшы','Traveler'):_people[i]['display_name']}${_people[i]['is_me']==true?t(' (вы)',' (сіз)',' (you)'):''}'),subtitle:Text(t('Ур. ${_people[i]['visits']} · Отзывы ${_people[i]['reviews']}','Деңгей ${_people[i]['visits']} · Пікір ${_people[i]['reviews']}','Lvl ${_people[i]['visits']} · Reviews ${_people[i]['reviews']}')),trailing:Text('${_people[i]['points']} ★',style:const TextStyle(color:gold))),
        ]),
      ])));
  }
}

class RewardsScreen extends StatefulWidget {
  const RewardsScreen({super.key});
  @override
  State<RewardsScreen> createState()=>_RewardsScreenState();
}
class _RewardsScreenState extends State<RewardsScreen> {
  SupabaseClient get _c=>Supabase.instance.client;
  Map<String,dynamic>? _p;
  String _gift='hoodie',_size='M';
  final _name=TextEditingController();
  bool _busy=true,_error=false;
  @override
  void initState(){super.initState();_load();}
  @override
  void dispose(){_name.dispose();super.dispose();}
  Future<void> _load() async {
    setState((){_busy=true;_error=false;});
    try { final p=await _c.rpc('qala_progress'); if(mounted) setState(()=>_p=Map<String,dynamic>.from(p as Map)); }
    catch(_){if(mounted)setState(()=>_error=true);}
    finally{if(mounted)setState(()=>_busy=false);}
  }
  Future<void> _submit(Tr t) async {
    if(_busy||_name.text.trim().length<2||_name.text.trim().length>100)return;
    setState(()=>_busy=true);
    try{await _c.rpc('qala_submit_reward',params:{'p_gift':_gift,'p_size':_gift=='mug'?null:_size,'p_name':_name.text.trim()}); if(mounted) {ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(t('Заявка отправлена','Өтінім жіберілді','Request submitted'))));await _load();}}
    catch(_){if(mounted){ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(t('Не удалось отправить. Проверьте условия и интернет.','Жіберілмеді. Шарттар мен интернетті тексеріңіз.','Could not submit. Check requirements and connection.'))));await _load();}}
    finally{if(mounted)setState(()=>_busy=false);}
  }
  @override
  Widget build(BuildContext context){
    final t=AppScope.of(context).t,p=_p;
    final eligible=!_error&&p!=null&&p['visits']==10&&p['photos']==10&&p['request']==null;
    final req=p?['request'] as Map?;
    final status={'pending':t('На рассмотрении','Қаралуда','Pending'),'approved':t('Одобрена','Мақұлданды','Approved'),'rejected':t('Отклонена','Қабылданбады','Rejected'),'issued':t('Выдана','Берілді','Issued')};
    final names={'hoodie':t('Худи','Худи','Hoodie'),'tshirt':t('Футболка','Футболка','T-shirt'),'mug':t('Кружка','Кесе','Mug')};
    return Scaffold(appBar:AppBar(title:Text(t('Награды QalaChronos','QalaChronos сыйлықтары','QalaChronos rewards'))),body:ListView(padding:const EdgeInsets.all(16),children:[
      const Icon(Icons.card_giftcard,color:gold,size:64),
      Text(t('Коллекция путешественника','Саяхатшы топтамасы','Traveler collection'),textAlign:TextAlign.center,style:const TextStyle(color:gold,fontSize:26,fontWeight:FontWeight.bold)),
      const SizedBox(height:12),Text(t('Демонстрационные изображения. Награда выдаётся только после проверки и при наличии программы подарков.','Көрнекі үлгілер. Сыйлық тек тексеруден кейін және бағдарлама қолжетімді болса беріледі.','Concept images. Rewards require review and an available reward program.')),
      if(_busy)const LinearProgressIndicator(),if(_error)TextButton(onPressed:_load,child:Text(t('Повторить загрузку','Қайта жүктеу','Retry'))),
      if(p!=null)Text(t('Посещения: ${p['visits']}/10 · Отзывы с фото: ${p['photos']}/10','Сапар: ${p['visits']}/10 · Фотопікір: ${p['photos']}/10','Visits: ${p['visits']}/10 · Photo reviews: ${p['photos']}/10')),
      if(req!=null)Card(child:ListTile(leading:const Icon(Icons.assignment_turned_in,color:gold),title:Text(status[req['status']]??''),subtitle:Text(names[req['gift']]??''))),
      for(final e in names.entries) Card(color:panelBg,clipBehavior:Clip.antiAlias,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(20),side:BorderSide(color:_gift==e.key?gold:Colors.transparent,width:2)),child:InkWell(onTap:_busy||req!=null?null:()=>setState(()=>_gift=e.key),child:Column(children:[Image.asset('assets/rewards/${e.key}.jpg',height:280,width:double.infinity,fit:BoxFit.cover),ListTile(leading:Icon(_gift==e.key?Icons.radio_button_checked:Icons.radio_button_off,color:gold),title:Text(e.value))]))),
      const SizedBox(height:10),Text(t('Бонус к любому подарку','Әр сыйлыққа қосымша','Bonus with every gift'),style:const TextStyle(color:gold,fontSize:20,fontWeight:FontWeight.bold)),
      ClipRRect(borderRadius:BorderRadius.circular(18),child:Image.asset('assets/rewards/bonus.jpg',fit:BoxFit.contain)),
      Text(t('Именные блокнот и ручка + грамота путешественника','Атаулы блокнот пен қалам + саяхатшы грамотасы','Personalized notebook and pen + traveler certificate')),
      if(req==null)...[
        const SizedBox(height:16),TextField(controller:_name,maxLength:100,enabled:!_busy,decoration:InputDecoration(labelText:t('Имя для грамоты','Грамотаға арналған есім','Name for certificate'),border:const OutlineInputBorder()),onChanged:(_)=>setState((){})),
        if(_gift!='mug')DropdownButtonFormField<String>(value:_size,decoration:InputDecoration(labelText:t('Размер','Өлшем','Size')),items:[for(final s in ['XS','S','M','L','XL','XXL'])DropdownMenuItem(value:s,child:Text(s))],onChanged:_busy?null:(v){if(v!=null)setState(()=>_size=v);}),
        const SizedBox(height:12),FilledButton.icon(onPressed:eligible&&!_busy&&_name.text.trim().length>=2?()=>_submit(t):null,icon:Icon(eligible?Icons.send:Icons.lock),label:Text(t('Отправить заявку','Өтінім жіберу','Submit request'))),
        if(!eligible)Text(t('Для заявки нужны 10 посещений и 10 отзывов с фотографиями.','Өтінімге 10 сапар және 10 фотопікір қажет.','A request requires 10 visits and 10 photo reviews.')),
      ],
    ]));
  }
}
