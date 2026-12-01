import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

enum AudioGuideError { none, notAvailable, failed }

/// Воспроизводит заранее записанный аудиогид из assets/audio/<lang>/<id>.mp3.
class AudioGuideController extends ChangeNotifier {
  final AudioPlayer _player = AudioPlayer();
  late final List<StreamSubscription<dynamic>> _subscriptions;
  bool _disposed = false;
  bool _busy = false;
  bool _playing = false;
  String? _track;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  double _speed = 1.0;
  AudioGuideError _error = AudioGuideError.none;

  AudioGuideController() {
    _subscriptions = [
      _player.onDurationChanged.listen((value) {
        if (_track == null) return;
        _duration = value;
        _notify();
      }),
      _player.onPositionChanged.listen((value) {
        if (_track == null) return;
        _position = value;
        _notify();
      }),
      _player.onPlayerComplete.listen((_) {
        _playing = false;
        _track = null;
        _position = Duration.zero;
        _duration = Duration.zero;
        _notify();
      }),
    ];
  }

  bool get playing => _playing;
  bool get busy => _busy;
  bool get hasTrack => _track != null;
  Duration get position => _position;
  Duration get duration => _duration;
  double get speed => _speed;
  AudioGuideError get error => _error;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> toggle(String id, String lang) async {
    if (_busy || _disposed) return;
    _busy = true;
    _error = AudioGuideError.none;
    _notify();
    final path = 'audio/$lang/$id.mp3';
    try {
      if (_track == path) {
        if (_playing) {
          await _player.pause();
          _playing = false;
        } else {
          await _player.resume();
          _playing = true;
        }
      } else {
        _track = null;
        _playing = false;
        _position = Duration.zero;
        _duration = Duration.zero;
        await _player.stop();
        final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
        if (_disposed) return;
        if (!manifest.listAssets().contains('assets/$path')) {
          _error = AudioGuideError.notAvailable;
          return;
        }
        _track = path;
        _speed = 1.0;
        await _player.play(AssetSource(path));
        if (_disposed) return;
        if (_track == path) _playing = true;
      }
    } catch (e, st) {
      debugPrint('Audio guide: $e\n$st');
      _error = AudioGuideError.failed;
      _track = null;
      _playing = false;
      _position = Duration.zero;
      _duration = Duration.zero;
      try { await _player.stop(); } catch (_) {}
    } finally {
      _busy = false;
      _notify();
    }
  }

  Future<void> jump(int seconds) async {
    if (_busy || _disposed || !hasTrack || _duration == Duration.zero) return;
    _busy = true;
    _notify();
    try {
      final ms = (_position.inMilliseconds + seconds * 1000)
          .clamp(0, _duration.inMilliseconds).toInt();
      await _player.seek(Duration(milliseconds: ms));
      if (hasTrack) _position = Duration(milliseconds: ms);
    } catch (e) {
      debugPrint('Audio guide seek: $e');
    } finally {
      _busy = false;
      _notify();
    }
  }

  Future<void> cycleSpeed() async {
    if (_busy || _disposed || !hasTrack) return;
    _busy = true;
    _notify();
    const rates = [1.0, 1.25, 1.5, 0.75];
    final next = rates[(rates.indexOf(_speed) + 1) % rates.length];
    try {
      await _player.setPlaybackRate(next);
      _speed = next;
    } catch (e) {
      debugPrint('Audio guide speed: $e');
    } finally {
      _busy = false;
      _notify();
    }
  }

  Future<void> _release() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    try {
      await _player.dispose();
    } catch (e) {
      debugPrint('Audio guide dispose: $e');
    }
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_release());
    super.dispose();
  }
}
