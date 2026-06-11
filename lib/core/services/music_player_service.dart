import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

class MusicPlayerService {
  MusicPlayerService();

  final AudioPlayer _player = AudioPlayer();

  Future<void> playAsset(
    String assetPath, {
    bool enabled = true,
    double volume = 1,
  }) async {
    if (!enabled) return;
    final bytes = await rootBundle.load(assetPath);
    await _player.stop();
    await _player.setVolume(volume);
    await _player.play(
      BytesSource(bytes.buffer.asUint8List()),
      mode: PlayerMode.mediaPlayer,
    );
  }

  Future<void> stop() async {
    await _player.stop();
  }

  Future<void> dispose() async {
    await _player.dispose();
  }
}
