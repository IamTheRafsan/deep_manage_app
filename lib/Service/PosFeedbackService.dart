import 'dart:math';
import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PosFeedbackService {
  static const String _hapticKey = 'pos_haptic_feedback_enabled';
  static const String _soundKey = 'pos_sound_feedback_enabled';

  static final AudioPlayer _audioPlayer = AudioPlayer();
  static Uint8List? _cachedBeepWav;

  /// Returns whether haptic vibration feedback is enabled for POS actions.
  static Future<bool> isHapticEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_hapticKey) ?? true;
  }

  /// Sets whether haptic vibration feedback is enabled.
  static Future<void> setHapticEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_hapticKey, enabled);
  }

  /// Returns whether sound/beep feedback is enabled for POS actions.
  static Future<bool> isSoundEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_soundKey) ?? true;
  }

  /// Sets whether sound/beep feedback is enabled.
  static Future<void> setSoundEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_soundKey, enabled);
  }

  /// Generates a crisp 1.2 kHz POS barcode scanner beep WAV audio in memory.
  static Uint8List _getBeepWav() {
    if (_cachedBeepWav != null) return _cachedBeepWav!;

    const int sampleRate = 44100;
    const double frequency = 1200.0; // 1.2 kHz crisp barcode scanner beep
    const double durationSeconds = 0.12; // 120 milliseconds
    final int numSamples = (sampleRate * durationSeconds).toInt();
    final int dataSize = numSamples * 2; // 16-bit PCM mono = 2 bytes per sample
    final int fileSize = 36 + dataSize;

    final buffer = Uint8List(44 + dataSize);
    final ByteData bd = ByteData.view(buffer.buffer);

    // RIFF Header
    buffer.setRange(0, 4, 'RIFF'.codeUnits);
    bd.setUint32(4, fileSize, Endian.little);
    buffer.setRange(8, 12, 'WAVE'.codeUnits);

    // fmt chunk
    buffer.setRange(12, 16, 'fmt '.codeUnits);
    bd.setUint32(16, 16, Endian.little); // Chunk size 16
    bd.setUint16(20, 1, Endian.little);  // PCM format
    bd.setUint16(22, 1, Endian.little);  // Mono
    bd.setUint32(24, sampleRate, Endian.little);
    bd.setUint32(28, sampleRate * 2, Endian.little); // Byte rate
    bd.setUint16(32, 2, Endian.little);  // Block align
    bd.setUint16(34, 16, Endian.little); // Bits per sample

    // data chunk
    buffer.setRange(36, 40, 'data'.codeUnits);
    bd.setUint32(40, dataSize, Endian.little);

    // Write PCM audio samples (sine wave with smooth envelope fade out)
    int offset = 44;
    for (int i = 0; i < numSamples; i++) {
      final double t = i / sampleRate;
      double envelope = 1.0;
      final int fadeStart = numSamples - (sampleRate * 0.02).toInt();
      if (i > fadeStart) {
        envelope = (numSamples - i) / (sampleRate * 0.02);
      }
      final double sample = sin(2 * pi * frequency * t) * envelope;
      final int sample16 = (sample * 28000).toInt().clamp(-32768, 32767);
      bd.setInt16(offset, sample16, Endian.little);
      offset += 2;
    }

    _cachedBeepWav = buffer;
    return buffer;
  }

  /// Triggers haptic vibration and audio beep feedback according to user preferences.
  static Future<void> triggerFeedback() async {
    final haptic = await isHapticEnabled();
    final sound = await isSoundEnabled();

    if (haptic) {
      await HapticFeedback.mediumImpact();
    }
    if (sound) {
      try {
        await SystemSound.play(SystemSoundType.click);
        final bytes = _getBeepWav();
        await _audioPlayer.stop();
        await _audioPlayer.play(BytesSource(bytes));
      } catch (e) {
        await SystemSound.play(SystemSoundType.click);
      }
    }
  }
}
