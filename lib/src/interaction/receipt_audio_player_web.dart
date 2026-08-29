import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

/// Browser audio adapter. Buffers stay local and playback requires activation.
class ReceiptAudioPlayer {
  ReceiptAudioPlayer();

  web.AudioContext? _audio;
  web.AudioBuffer? _sound;
  web.AudioBufferSourceNode? _playing;
  web.GainNode? _gain;
  bool _audioDisposed = false;
  int _soundRequest = 0;

  bool get audioSupported => true;
  Future<void> prepareSound(Uint8List bytes) async {
    if (_audioDisposed) return;
    final request = ++_soundRequest;
    try {
      final audio = _audio ??= web.AudioContext();
      final buffer = await audio.decodeAudioData(bytes.buffer.toJS).toDart;
      if (_audioDisposed || request != _soundRequest) return;
      if (buffer.duration > 3) {
        throw StateError('Choose a sound shorter than 3 seconds.');
      }
      stopSound();
      _sound = buffer;
    } on StateError {
      rethrow;
    } catch (_) {
      throw StateError(
        'Cannot decode this sound. Try a short WAV or MP3 file.',
      );
    }
  }

  Future<void> unlockSound() async {
    if (_audioDisposed || _audio == null) return;
    try {
      await _audio!.resume().toDart;
    } catch (_) {
      throw StateError(
        'Sound is blocked. Interact with the printer to enable playback.',
      );
    }
  }

  Future<void> playSound(double volume) async {
    if (_audioDisposed) return;
    if (!volume.isFinite || volume < 0 || volume > 1) {
      throw StateError('Volume must be between 0 and 1.');
    }
    final audio = _audio;
    if (audio == null || _sound == null) {
      throw StateError(
        'Sound is not ready. Check your audio asset, then tear again.',
      );
    }
    if (audio.state != 'running') {
      await audio.resume().toDart;
    }
    if (_audioDisposed) return;
    stopSound();
    final gain = _gain = audio.createGain()..gain.value = volume;
    gain.connect(audio.destination);
    final source = _playing = audio.createBufferSource()..buffer = _sound;
    source.connect(gain);
    source.onended = ((web.Event _) {
      source.disconnect();
      gain.disconnect();
      if (_playing == source) {
        _playing = null;
        _gain = null;
      }
    }).toJS;
    source.start();
  }

  void stopSound() {
    final source = _playing;
    _playing = null;
    if (source != null) {
      source.onended = null;
      source.stop();
      source.disconnect();
    }
    _gain?.disconnect();
    _gain = null;
  }

  Future<void> disposeAudio() async {
    _audioDisposed = true;
    _soundRequest++;
    stopSound();
    _sound = null;
    final audio = _audio;
    _audio = null;
    if (audio != null) await audio.close().toDart;
  }
}
