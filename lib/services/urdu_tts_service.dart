import 'package:flutter_tts/flutter_tts.dart';

/// Lazy text-to-speech helper shared by the Cards and Speak tabs.
/// Nothing is initialised until the first time a speaker button is pressed,
/// so the app starts instantly and never asks for audio resources early.
class UrduTtsService {
  UrduTtsService._();
  static final UrduTtsService instance = UrduTtsService._();

  final FlutterTts _tts = FlutterTts();
  bool _ready = false;
  bool _urduVoiceAvailable = false;

  Future<void> _init() async {
    if (_ready) return;
    try {
      final available = await _tts.isLanguageAvailable('ur-PK');
      // Android returns bool, iOS returns int (1 = available).
      _urduVoiceAvailable = available == true || available == 1;
    } catch (_) {
      _urduVoiceAvailable = false;
    }
    await _tts.setSpeechRate(0.42); // slow & clear for learners
    await _tts.setPitch(1.0);
    await _tts.setVolume(1.0);
    _ready = true;
  }

  /// Speaks the word. Uses a real Urdu voice if the device has one,
  /// otherwise falls back to reading the Roman spelling with an Indian
  /// English voice. Returns false if nothing could be played.
  Future<bool> speak({required String urdu, required String roman}) async {
    try {
      await _init();
      await _tts.stop();
      if (_urduVoiceAvailable) {
        await _tts.setLanguage('ur-PK');
        await _tts.speak(urdu);
      } else {
        await _tts.setLanguage('en-IN');
        await _tts.speak(roman);
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }
}
