import 'package:flutter/foundation.dart';

/// An application-owned sound asset. No playback plugin is required by the UI.
@immutable
class ReceiptSound {
  const ReceiptSound.asset(this.asset);

  /// Asset key to resolve with the host application's audio player.
  final String asset;
}

/// Optional audio policy, separate from receipt content and global device mute.
/// Pass to ReceiptPrinter.audio, or use with your own tear callback.
@immutable
class ReceiptAudioConfig {
  const ReceiptAudioConfig({
    this.enabled = false,
    this.ripSound = true,
    this.volume = .6,
    this.sound,
    this.onPlay,
    this.onError,
  }) : assert(volume >= 0 && volume <= 1);

  final bool enabled;
  final bool ripSound;
  final double volume;

  /// Null selects the bundled web tear sound or the native adapter default.
  final ReceiptSound? sound;

  /// Native playback adapter; web uses the bundled sound when omitted.
  final ValueChanged<ReceiptAudioConfig>? onPlay;

  /// Called if playback is unavailable or blocked. Visual interaction continues.
  final ValueChanged<Object>? onError;

  bool get audible => enabled && ripSound && volume > 0;
}
