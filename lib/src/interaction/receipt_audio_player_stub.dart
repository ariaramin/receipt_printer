import 'dart:typed_data';

/// Native apps supply their existing player through ReceiptAudioConfig.onPlay.
class ReceiptAudioPlayer {
  bool get audioSupported => false;
  Future<void> prepareSound(Uint8List bytes) async {}
  Future<void> unlockSound() async {}
  Future<void> playSound(double volume) async {}
  void stopSound() {}
  Future<void> disposeAudio() async {}
}
