import '../community_screen.dart';
import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/app_theme.dart';
import '../../data/landmarks.dart';
import '../../services/supabase_config.dart';
import '../../state/app_scope.dart';
import '../../widgets/page_list.dart';
import '../../widgets/section_title.dart';
import '../../widgets/wide_button.dart';
import '../auth_screen.dart';
import '../language_screen.dart';
import '../onboarding_screen.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final t = state.t;
    final seenCount = landmarks.where((l) => state.isSeen(l.id)).length;
    return PageList(children: [
      SectionTitle(t('Профиль', 'Профиль', 'Profile')),
      const _AccountCard(),
      FilledButton.icon(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CommunityScreen())),
        icon: const Icon(Icons.emoji_events_outlined),
        label: Text(t('Уровни, топ и награды', 'Деңгейлер, рейтинг және сыйлықтар', 'Levels, ranking and rewards')),
      ),
      SectionTitle(t('Изученные здания', 'Зерттелген ғимараттар', 'Explored landmarks')),
      Text('$seenCount / ${landmarks.length}'),
      LinearProgressIndicator(value: seenCount / landmarks.length),
      WideButton(t('Изменить язык', 'Тілді өзгерту', 'Change language'), () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LanguageScreen(popAfter: true)))),
      WideButton(t('Повторить знакомство', 'Қайта танысу', 'Repeat onboarding'), () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OnboardingScreen(replay: true)))),
    ]);
  }
}

class _AccountCard extends StatefulWidget {
  const _AccountCard();
  @override
  State<_AccountCard> createState() => _AccountCardState();
}

class _AccountCardState extends State<_AccountCard> {
  static const _bucket = 'qalachronos-avatars';
  StreamSubscription<AuthState>? _subscription;
  User? _user;
  Uint8List? _avatar;
  bool _busy = false;
  bool _loading = false;
  bool _loadError = false;
  int _generation = 0;

  SupabaseClient get _client => Supabase.instance.client;
  String _path(String uid) => '$uid/avatar.png';

  @override
  void initState() {
    super.initState();
    if (!SupabaseConfig.ready) return;
    _user = _client.auth.currentUser;
    _subscription = _client.auth.onAuthStateChange.listen((_) {
      if (!mounted) return;
      final next = _client.auth.currentUser;
      final changed = next?.id != _user?.id;
      setState(() {
        _user = next;
        if (changed) {
          _generation++;
          _avatar = null;
          _loading = false;
          _loadError = false;
          _busy = false;
        }
      });
      if (changed && next != null) _loadAvatar(next.id);
    }, onError: (Object error, StackTrace stack) {
      debugPrint('Supabase auth stream error');
    });
    if (_user != null) _loadAvatar(_user!.id);
  }

  @override
  void dispose() {
    _generation++;
    _subscription?.cancel();
    super.dispose();
  }

  bool _active(String uid, int generation) => mounted && _user?.id == uid && _generation == generation;

  Future<void> _loadAvatar(String uid) async {
    final generation = ++_generation;
    setState(() { _loading = true; _loadError = false; });
    try {
      final storage = _client.storage.from(_bucket);
      final objects = await storage.list(path: uid);
      final Uint8List? bytes = objects.any((item) => item.name == 'avatar.png')
          ? await storage.download(_path(uid)) : null;
      if (_active(uid, generation)) setState(() => _avatar = bytes);
    } catch (_) {
      if (_active(uid, generation)) setState(() => _loadError = true);
    } finally {
      if (_active(uid, generation)) setState(() => _loading = false);
    }
  }

  void _message(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _pickAvatar() async {
    final uid = _user?.id;
    if (uid == null || _busy || _loading) return;
    final generation = ++_generation;
    final t = AppScope.read(context).t;
    setState(() => _busy = true);
    try {
      final file = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1024, maxHeight: 1024, imageQuality: 85);
      if (file == null || !_active(uid, generation)) return;
      if (await file.length() > 15 * 1024 * 1024) {
        _message(t('Выберите фото до 15 МБ.', '15 МБ-тан аспайтын фото таңдаңыз.', 'Choose a photo under 15 MB.'));
        return;
      }
      final raw = await file.readAsBytes();
      final codec = await ui.instantiateImageCodec(raw, targetWidth: 512, targetHeight: 512, allowUpscaling: false);
      Uint8List bytes;
      try {
        final frame = await codec.getNextFrame();
        try {
          final data = await frame.image.toByteData(format: ui.ImageByteFormat.png);
          if (data == null) throw StateError('Invalid image');
          bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
        } finally { frame.image.dispose(); }
      } finally { codec.dispose(); }
      if (!_active(uid, generation)) return;
      await _client.storage.from(_bucket).uploadBinary(_path(uid), bytes,
        fileOptions: const FileOptions(upsert: true, contentType: 'image/png', cacheControl: '0'));
      if (!_active(uid, generation)) return;
      setState(() { _avatar = bytes; _loadError = false; });
      _message(t('Аватар сохранён', 'Аватар сақталды', 'Avatar saved'));
    } catch (_) {
      if (_active(uid, generation)) _message(t('Не удалось загрузить фото. Проверьте формат, интернет и правила Storage.', 'Фото жүктелмеді. Форматты, интернетті және Storage ережелерін тексеріңіз.', 'Could not upload photo. Check the format, connection and Storage policies.'));
    } finally {
      if (_active(uid, generation)) setState(() => _busy = false);
    }
  }

  Future<void> _signOut() async {
    if (_busy) return;
    final t = AppScope.read(context).t;
    setState(() => _busy = true);
    try {
      await _client.auth.signOut(scope: SignOutScope.local);
    } catch (_) {
      _message(t('Не удалось выйти. Попробуйте ещё раз.', 'Шығу мүмкін болмады. Қайта көріңіз.', 'Could not sign out. Try again.'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openAuth(bool register) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => AuthScreen(register: register)));
    if (!mounted) return;
    final next = _client.auth.currentUser;
    if (next?.id != _user?.id) {
      setState(() { _generation++; _user = next; _avatar = null; _loading = false; _loadError = false; _busy = false; });
      if (next != null) _loadAvatar(next.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppScope.of(context).t;
    final user = _user;
    final name = user?.userMetadata?['display_name'];
    final label = name is String && name.trim().isNotEmpty ? name : t('Путешественник', 'Саяхатшы', 'Traveler');
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: panelBg, borderRadius: BorderRadius.circular(24), border: Border.all(color: gold.withOpacity(0.35))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Center(child: Stack(clipBehavior: Clip.none, children: [
          CircleAvatar(radius: 53, backgroundColor: gold, child: CircleAvatar(radius: 50, backgroundColor: darkBg,
            child: _avatar == null ? const Icon(Icons.person_outline, size: 54, color: gold) : ClipOval(child: Image.memory(_avatar!, width: 100, height: 100, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.person_outline, size: 54, color: gold))))),
          if (user != null) Positioned(right: -5, bottom: -5, child: IconButton.filled(onPressed: _busy || _loading ? null : _pickAvatar, tooltip: t('Изменить фото', 'Фотосуретті өзгерту', 'Change photo'), icon: const Icon(Icons.photo_camera_outlined))),
        ])),
        const SizedBox(height: 14),
        Text(user == null ? t('Гость', 'Қонақ', 'Guest') : label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: gold)),
        const SizedBox(height: 8),
        if (!SupabaseConfig.ready)
          Text(t('Аккаунты пока не подключены. Настройте Supabase.', 'Аккаунттар әлі қосылмаған. Supabase баптаңыз.', 'Accounts are not connected yet. Configure Supabase.'), textAlign: TextAlign.center)
        else if (user == null) ...[
          Text(t('Войдите или создайте личный аккаунт.', 'Жеке аккаунтқа кіріңіз немесе тіркеліңіз.', 'Sign in or create a personal account.'), textAlign: TextAlign.center),
          const SizedBox(height: 16),
          FilledButton(onPressed: () => _openAuth(false), child: Text(t('Войти', 'Кіру', 'Sign in'))),
          OutlinedButton(onPressed: () => _openAuth(true), child: Text(t('Зарегистрироваться', 'Тіркелу', 'Register'))),
        ] else ...[
          Text(user.email ?? '', textAlign: TextAlign.center),
          const SizedBox(height: 12),
          if (_busy || _loading) const LinearProgressIndicator(),
          if (_loadError) TextButton(onPressed: _busy ? null : () => _loadAvatar(user.id), child: Text(t('Повторить загрузку фото', 'Фотосуретті қайта жүктеу', 'Retry loading photo'))),
          OutlinedButton.icon(onPressed: _busy || _loading ? null : _pickAvatar, icon: const Icon(Icons.photo_library_outlined), label: Text(t('Выбрать фото', 'Фото таңдау', 'Choose photo'))),
          TextButton.icon(onPressed: _busy ? null : _signOut, icon: const Icon(Icons.logout), label: Text(t('Выйти из аккаунта', 'Аккаунттан шығу', 'Sign out'))),
        ],
      ]),
    );
  }
}
