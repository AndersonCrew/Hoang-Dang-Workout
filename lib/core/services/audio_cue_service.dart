import 'dart:math';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';

class AudioCueService {
  AudioCueService();

  final AudioPlayer _player = AudioPlayer();

  Future<void> playTick({required bool enabled}) async {
    if (!enabled) return;
    await _playTone(frequency: 980, durationMs: 95, volume: 0.9);
  }

  Future<void> playCompletion({required bool enabled}) async {
    if (!enabled) return;
    await _playTone(frequency: 720, durationMs: 260, volume: 1);
  }

  Future<void> playCountdown({required bool enabled}) async {
    if (!enabled) return;
    await _playTone(frequency: 1180, durationMs: 160, volume: 1);
  }

  Future<void> playReady({required bool enabled}) async {
    if (!enabled) return;
    await _playTone(frequency: 1480, durationMs: 420, volume: 1);
  }

  Future<void> _playTone({
    required int frequency,
    required int durationMs,
    required double volume,
  }) async {
    await _player.stop();
    await _player.setVolume(1);
    await _player.play(
      BytesSource(_createWavTone(frequency, durationMs, volume)),
      mode: PlayerMode.lowLatency,
    );
  }

  Uint8List _createWavTone(int frequency, int durationMs, double volume) {
    const sampleRate = 44100;
    const channels = 1;
    const bitsPerSample = 16;
    final sampleCount = (sampleRate * durationMs / 1000).round();
    final dataLength = sampleCount * channels * bitsPerSample ~/ 8;
    final bytes = ByteData(44 + dataLength);

    void writeString(int offset, String value) {
      for (var i = 0; i < value.length; i++) {
        bytes.setUint8(offset + i, value.codeUnitAt(i));
      }
    }

    writeString(0, 'RIFF');
    bytes.setUint32(4, 36 + dataLength, Endian.little);
    writeString(8, 'WAVE');
    writeString(12, 'fmt ');
    bytes.setUint32(16, 16, Endian.little);
    bytes.setUint16(20, 1, Endian.little);
    bytes.setUint16(22, channels, Endian.little);
    bytes.setUint32(24, sampleRate, Endian.little);
    bytes.setUint32(
      28,
      sampleRate * channels * bitsPerSample ~/ 8,
      Endian.little,
    );
    bytes.setUint16(32, channels * bitsPerSample ~/ 8, Endian.little);
    bytes.setUint16(34, bitsPerSample, Endian.little);
    writeString(36, 'data');
    bytes.setUint32(40, dataLength, Endian.little);

    for (var i = 0; i < sampleCount; i++) {
      final envelope = min(1.0, i / 240) * min(1.0, (sampleCount - i) / 240);
      final sample =
          sin(2 * pi * frequency * i / sampleRate) * volume * envelope;
      bytes.setInt16(44 + i * 2, (sample * 32767).round(), Endian.little);
    }

    return bytes.buffer.asUint8List();
  }
}
