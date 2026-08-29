import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'receipt_audio_config.dart';
import 'receipt_audio_player_stub.dart'
    if (dart.library.js_interop) 'receipt_audio_player_web.dart';

/// Keeps playback lifecycle separate from rendering and tear physics.
class ReceiptAudioHost extends StatefulWidget {
  const ReceiptAudioHost({
    required this.config,
    required this.builder,
    super.key,
  });
  final ReceiptAudioConfig config;
  final Widget Function(VoidCallback tear) builder;
  @override
  State<ReceiptAudioHost> createState() => _ReceiptAudioHostState();
}

class _ReceiptAudioHostState extends State<ReceiptAudioHost> {
  final _player = ReceiptAudioPlayer();
  int _request = 0;
  Future<void>? _preparation;
  bool _soundReady = false;
  @override
  void initState() {
    super.initState();
    _warm();
  }

  void _warm() {
    if (!widget.config.audible ||
        !_player.audioSupported ||
        widget.config.onPlay != null ||
        _preparation != null) {
      return;
    }
    _preparation ??= _prepare();
    unawaited(
      _preparation!.catchError((Object error) {
        _report(error);
      }),
    );
  }

  @override
  void didUpdateWidget(ReceiptAudioHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.config.audible) _player.stopSound();
    if (oldWidget.config.sound?.asset != widget.config.sound?.asset) {
      _request++;
      _preparation = null;
      _soundReady = false;
    }
    _warm();
  }

  void _report(Object error) {
    if (mounted) widget.config.onError?.call(error);
  }

  Future<void> _prepare() async {
    final request = ++_request;
    final sound =
        widget.config.sound?.asset ??
        'packages/receipt_printer/assets/paper-tear.wav';
    final data = await rootBundle.load(sound);
    if (!mounted || request != _request) return;
    await _player.prepareSound(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    );
    if (mounted && request == _request) _soundReady = true;
  }

  Future<void> _unlock() async {
    if (!widget.config.audible ||
        !_player.audioSupported ||
        widget.config.onPlay != null) {
      return;
    }
    try {
      await (_preparation ??= _prepare());
      if (mounted) await _player.unlockSound();
    } catch (error) {
      _report(error);
    }
  }

  void _tear() {
    final config = widget.config;
    if (!config.audible) return;
    try {
      if (config.onPlay != null) {
        config.onPlay!(config);
      } else if (_player.audioSupported) {
        if (!_soundReady) {
          throw StateError('Sound is not ready. Check your audio asset.');
        }
        unawaited(_player.playSound(config.volume).catchError(_report));
      } else {
        throw UnsupportedError(
          'Supply ReceiptAudioConfig.onPlay on native platforms.',
        );
      }
    } catch (error) {
      _report(error);
    }
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (_) => unawaited(_unlock()),
    child: Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: (_, _) {
        unawaited(_unlock());
        return KeyEventResult.ignored;
      },
      child: widget.builder(_tear),
    ),
  );
  @override
  void dispose() {
    _request++;
    unawaited(
      _player.disposeAudio().catchError((Object error) {
        FlutterError.reportError(FlutterErrorDetails(exception: error));
      }),
    );
    super.dispose();
  }
}
