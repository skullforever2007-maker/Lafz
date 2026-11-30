import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:speech_to_text/speech_recognition_result.dart';
import '../../services/urdu_tts_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/painters/architectural_painters.dart';

// See flashcards_screen.dart: declare this font in pubspec.yaml for the
// Nastaliq look. Without it Flutter falls back to the default font.
const String _urduFont = 'NotoNastaliqUrdu';

const Color _gold = Color(0xFFD9B13A);
const Color _teal = Color(0xFF1FA89A);
const Color _headerTop = Color(0xFF22604A);
const Color _headerBottom = Color(0xFF3F7D5B);

// ============================================================================
// DATA
// ============================================================================

class _SpeechWord {
  final String urdu;
  final String roman;
  final String english;
  final String tip;

  /// Everything the recogniser might legitimately return for this word
  /// (Urdu script or Roman spellings).
  final List<String> accepted;

  const _SpeechWord({
    required this.urdu,
    required this.roman,
    required this.english,
    required this.tip,
    required this.accepted,
  });
}

const List<_SpeechWord> _words = [
  _SpeechWord(
    urdu: 'شکریہ',
    roman: 'Shukriya',
    english: 'Thank you',
    tip: 'Stress the first syllable — Shuk-riya. Keep the "r" soft.',
    accepted: ['شکریہ', 'شکریا', 'shukriya', 'shukria', 'shukriyah'],
  ),
  _SpeechWord(
    urdu: 'سلام',
    roman: 'Salaam',
    english: 'Peace / Hello',
    tip: 'Stretch the second vowel — Sa-laam — and end with a soft "m".',
    accepted: ['سلام', 'salaam', 'salam', 'salaam alaikum'],
  ),
  _SpeechWord(
    urdu: 'خدا حافظ',
    roman: 'Khuda Hafiz',
    english: 'Goodbye',
    tip: 'Say "Kh" from the back of the throat, like the "ch" in "loch".',
    accepted: ['خدا حافظ', 'خدا حافظ', 'khuda hafiz', 'khuda hafez', 'allah hafiz'],
  ),
  _SpeechWord(
    urdu: 'زندگی',
    roman: 'Zindagi',
    english: 'Life',
    tip: 'Keep the "g" hard — Zin-da-gi — and let the final "i" ring long.',
    accepted: ['زندگی', 'zindagi', 'zindagee', 'zindgi'],
  ),
  _SpeechWord(
    urdu: 'دوست',
    roman: 'Dost',
    english: 'Friend',
    tip: 'Short, crisp vowel — "dohst" — and release the final "t" lightly.',
    accepted: ['دوست', 'dost', 'dohst'],
  ),
  _SpeechWord(
    urdu: 'محبت',
    roman: 'Mohabbat',
    english: 'Love',
    tip: 'Double the "b" slightly — Mo-hab-bat — and stress the middle.',
    accepted: ['محبت', 'mohabbat', 'muhabbat', 'mohabat'],
  ),
];

enum _Verdict { great, close, retry, nothing }

class _Attempt {
  final _Verdict verdict;
  final int percent;
  final String heard;

  const _Attempt(this.verdict, this.percent, this.heard);
}

// ============================================================================
// SCREEN
// ============================================================================

class SpeechScreenBody extends StatefulWidget {
  /// Called when the back button is pressed (the shell sends the user Home).
  final VoidCallback? onBack;

  const SpeechScreenBody({super.key, this.onBack});

  @override
  State<SpeechScreenBody> createState() => _SpeechScreenBodyState();
}

class _SpeechScreenBodyState extends State<SpeechScreenBody>
    with TickerProviderStateMixin {
  static const List<double> _baseHeights = [
    26, 46, 34, 64, 40, 74, 52, 36, 66, 44, 76, 38, 60, 32, 50, 28, 40,
  ];

  final stt.SpeechToText _speech = stt.SpeechToText();

  late final AnimationController _waveCtrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );
  late final AnimationController _pulseCtrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 850),
  );
  final ValueNotifier<double> _level = ValueNotifier<double>(0);

  bool _speechReady = false;
  bool _urduLocaleFound = false;
  bool _warnedAboutLocale = false;
  String? _localeId;

  bool _holding = false; // finger currently on the mic
  bool _listening = false; // recogniser running
  bool _evaluated = true; // result already produced for this attempt
  String _heard = '';
  _Attempt? _attempt;
  int _wordIndex = 0;

  double _minLevel = double.infinity;
  double _maxLevel = -double.infinity;
  Timer? _fallbackTimer;

  _SpeechWord get _word => _words[_wordIndex];

  @override
  void dispose() {
    _fallbackTimer?.cancel();
    _speech.cancel();
    _waveCtrl.dispose();
    _pulseCtrl.dispose();
    _level.dispose();
    UrduTtsService.instance.stop();
    super.dispose();
  }

  // --------------------------------------------------------------------------
  // SPEECH RECOGNITION
  // --------------------------------------------------------------------------

  /// Initialised lazily on the first press, so the microphone permission
  /// dialog appears only when the learner actually tries to record.
  Future<bool> _ensureSpeech() async {
    if (_speechReady) return true;
    try {
      _speechReady = await _speech.initialize(
        onStatus: _onStatus,
        onError: _onError,
      );
      if (_speechReady) {
        final locales = await _speech.locales();
        for (final l in locales) {
          final id = l.localeId.toLowerCase().replaceAll('-', '_');
          if (id.startsWith('ur')) {
            _localeId = l.localeId;
            _urduLocaleFound = true;
            break;
          }
        }
      }
    } catch (_) {
      _speechReady = false;
    }
    return _speechReady;
  }

  Future<void> _startHold() async {
    _holding = true;
    HapticFeedback.mediumImpact();
    UrduTtsService.instance.stop();
    setState(() {
      _attempt = null;
      _heard = '';
    });

    final ok = await _ensureSpeech();
    if (!ok) {
      _holding = false;
      _showSnack(
        'Microphone or speech recognition is unavailable. '
            'Please allow microphone access in Settings.',
      );
      return;
    }
    if (!_holding) return; // finger lifted while permission dialog was open

    if (!_urduLocaleFound && !_warnedAboutLocale) {
      _warnedAboutLocale = true;
      _showSnack(
        'Urdu voice pack not found — using your device language. '
            'Say the word clearly.',
      );
    }

    _minLevel = double.infinity;
    _maxLevel = -double.infinity;
    _level.value = 0;
    _heard = '';
    _evaluated = false;
    setState(() => _listening = true);
    _waveCtrl.repeat();
    _pulseCtrl.repeat(reverse: true);

    try {
      await _speech.listen(
        onResult: _onResult,
        localeId: _localeId,
        listenFor: const Duration(seconds: 20),
        pauseFor: const Duration(seconds: 6),
        onSoundLevelChange: _onSound,
        listenOptions: stt.SpeechListenOptions(
          partialResults: true,
          cancelOnError: true,
        ),
      );
    } catch (_) {
      _finish();
    }
  }

  Future<void> _endHold() async {
    _holding = false;
    if (!_listening) return;
    HapticFeedback.lightImpact();
    await _speech.stop();
    // If the engine never delivers a final result, evaluate what we have.
    _fallbackTimer?.cancel();
    _fallbackTimer = Timer(const Duration(milliseconds: 1800), _finish);
  }

  void _onResult(SpeechRecognitionResult result) {
    if (!mounted || _evaluated) return;
    setState(() => _heard = result.recognizedWords);
    if (result.finalResult) _finish();
  }

  void _onSound(double level) {
    if (level < _minLevel) _minLevel = level;
    if (level > _maxLevel) _maxLevel = level;
    final range = _maxLevel - _minLevel;
    final norm =
    range < 1 ? 0.5 : ((level - _minLevel) / range).clamp(0.0, 1.0);
    _level.value = _level.value * 0.5 + norm.toDouble() * 0.5;
  }

  void _onStatus(String status) {
    if ((status == 'done' || status == 'notListening') && _listening) {
      Future.delayed(const Duration(milliseconds: 350), () {
        if (mounted) _finish();
      });
    }
  }

  void _onError(dynamic error) {
    if (!mounted) return;
    if (_listening) _finish();
  }

  /// Ends the attempt exactly once and shows the verdict.
  void _finish() {
    if (_evaluated || !mounted) return;
    _evaluated = true;
    _fallbackTimer?.cancel();
    _waveCtrl.stop();
    _pulseCtrl.stop();
    _pulseCtrl.value = 0;
    _level.value = 0;
    setState(() {
      _listening = false;
      _attempt = _evaluate(_heard);
    });
  }

  // --------------------------------------------------------------------------
  // SCORING
  // --------------------------------------------------------------------------

  String _normalize(String input) {
    var s = input.toLowerCase();
    s = s
        .replaceAll(RegExp(r'[\u064B-\u065F\u0670]'), '') // diacritics
        .replaceAll('\u064A', '\u06CC') // ي -> ی
        .replaceAll('\u0649', '\u06CC') // ى -> ی
        .replaceAll('\u0643', '\u06A9') // ك -> ک
        .replaceAll('\u0629', '\u06C1') // ة -> ہ
        .replaceAll('\u06C3', '\u06C1') // ۃ -> ہ
        .replaceAll('\u06BE', '\u06C1') // ھ -> ہ
        .replaceAll('\u200C', '')
        .replaceAll('\u200D', '');
    return s.replaceAll(RegExp(r'[^a-z0-9\u0600-\u06FF]'), '');
  }

  int _levenshtein(String a, String b) {
    if (a == b) return 0;
    if (a.isEmpty) return b.length;
    if (b.isEmpty) return a.length;
    var prev = List<int>.generate(b.length + 1, (i) => i);
    for (var i = 1; i <= a.length; i++) {
      final curr = List<int>.filled(b.length + 1, 0);
      curr[0] = i;
      for (var j = 1; j <= b.length; j++) {
        final cost = a[i - 1] == b[j - 1] ? 0 : 1;
        curr[j] = math.min(
          math.min(curr[j - 1] + 1, prev[j] + 1),
          prev[j - 1] + cost,
        );
      }
      prev = curr;
    }
    return prev[b.length];
  }

  _Attempt _evaluate(String heard) {
    final cleaned = _normalize(heard);
    if (cleaned.isEmpty) return const _Attempt(_Verdict.nothing, 0, '');

    double best = 0;
    for (final target in _word.accepted) {
      final t = _normalize(target);
      final maxLen = math.max(cleaned.length, t.length);
      final sim = 1 - _levenshtein(cleaned, t) / maxLen;
      if (sim > best) best = sim;
    }

    final percent = (best * 100).round();
    final verdict = best >= 0.8
        ? _Verdict.great
        : best >= 0.5
        ? _Verdict.close
        : _Verdict.retry;
    return _Attempt(verdict, percent, heard.trim());
  }

  // --------------------------------------------------------------------------
  // ACTIONS
  // --------------------------------------------------------------------------

  void _nextWord() {
    _fallbackTimer?.cancel();
    if (_listening) _speech.cancel();
    _evaluated = true;
    _holding = false;
    _waveCtrl.stop();
    _pulseCtrl.stop();
    _pulseCtrl.value = 0;
    _level.value = 0;
    UrduTtsService.instance.stop();
    setState(() {
      _listening = false;
      _wordIndex = (_wordIndex + 1) % _words.length;
      _attempt = null;
      _heard = '';
    });
  }

  Future<void> _playWord() async {
    final ok = await UrduTtsService.instance.speak(
      urdu: _word.urdu,
      roman: _word.roman,
    );
    if (!ok) _showSnack('Voice playback is not available on this device.');
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppColors.forestGreen,
        ),
      );
  }

  // --------------------------------------------------------------------------
  // UI
  // --------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: BackgroundWatermarkPainter()),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 70,
            child: IgnorePointer(
              child: Center(
                child: CustomPaint(
                  size: const Size(300, 190),
                  painter: MosqueSilhouettePainter(
                    color: AppColors.sageGreen.withOpacity(0.10),
                  ),
                ),
              ),
            ),
          ),
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeader(),
                const SizedBox(height: 26),
                _buildWaveform(),
                const SizedBox(height: 18),
                _buildMicButton(),
                const SizedBox(height: 14),
                _buildStatusArea(),
                const SizedBox(height: 18),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _buildTipCard(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _headerCircleButton(IconData icon, VoidCallback? onTap) {
    return Material(
      color: Colors.white.withOpacity(0.16),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(icon, color: Colors.white, size: 26),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return ClipRRect(
      borderRadius: const BorderRadius.only(
        bottomLeft: Radius.circular(38),
        bottomRight: Radius.circular(38),
      ),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_headerTop, _headerBottom],
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: Align(
                alignment: const Alignment(0, -0.1),
                child: CustomPaint(
                  size: const Size(210, 210),
                  painter: LotusFlowerPainter(opacity: 0.20),
                ),
              ),
            ),
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 26),
                child: Column(
                  children: [
                    Row(
                      children: [
                        _headerCircleButton(
                          Icons.chevron_left_rounded,
                          widget.onBack,
                        ),
                        const Expanded(
                          child: Column(
                            children: [
                              Text(
                                'Speech Recognition',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'SAY THIS WORD',
                                style: TextStyle(
                                  color: Color(0xFFCFE0D2),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 1.6,
                                ),
                              ),
                            ],
                          ),
                        ),
                        _headerCircleButton(
                          Icons.skip_next_rounded,
                          _nextWord,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _playWord,
                      child: Column(
                        children: [
                          Text(
                            _word.urdu,
                            textDirection: TextDirection.rtl,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontFamily: _urduFont,
                              color: _gold,
                              fontSize: 60,
                              fontWeight: FontWeight.w600,
                              height: 1.7,
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _word.roman,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 29,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                Icons.volume_up_rounded,
                                color: Colors.white.withOpacity(0.7),
                                size: 20,
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '"${_word.english}"',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.82),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWaveform() {
    return SizedBox(
      height: 84,
      child: AnimatedBuilder(
        animation: Listenable.merge([_waveCtrl, _level]),
        builder: (context, _) {
          final t = _waveCtrl.value;
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: List.generate(_baseHeights.length, (i) {
              var h = _baseHeights[i];
              if (_listening) {
                final wobble =
                    0.5 + 0.5 * math.sin(t * 2 * math.pi * 2 + i * 0.75);
                final amp = 0.18 + 0.82 * (_level.value * 0.75 + 0.25 * wobble);
                h = 10 + (_baseHeights[i] - 10) * amp;
              }
              return Container(
                width: 5,
                height: h,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color: i.isEven ? _teal : _gold,
                  borderRadius: BorderRadius.circular(3),
                ),
              );
            }),
          );
        },
      ),
    );
  }

  Widget _buildMicButton() {
    return Center(
      child: GestureDetector(
        onLongPressStart: (_) => _startHold(),
        onLongPressEnd: (_) => _endHold(),
        onLongPressCancel: _endHold,
        onTap: () => _showSnack('Press and hold the mic, then say the word.'),
        child: AnimatedBuilder(
          animation: _pulseCtrl,
          builder: (context, child) {
            final scale = _listening ? 1.0 + 0.12 * _pulseCtrl.value : 1.0;
            return Transform.scale(scale: scale, child: child);
          },
          child: Container(
            width: 152,
            height: 152,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _gold.withOpacity(_listening ? 0.32 : 0.22),
            ),
            alignment: Alignment.center,
            child: Container(
              width: 104,
              height: 104,
              decoration: BoxDecoration(
                color: _gold,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: _gold.withOpacity(0.45),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Icon(
                _listening ? Icons.mic_rounded : Icons.mic_none_rounded,
                color: AppColors.forestGreen,
                size: 40,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusArea() {
    final attempt = _attempt;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: AnimatedSize(
        duration: const Duration(milliseconds: 220),
        alignment: Alignment.topCenter,
        child: Column(
          children: [
            Text(
              _listening ? 'Listening… release when done' : 'Hold to record',
              style: TextStyle(
                color: _listening
                    ? AppColors.forestGreen
                    : const Color(0xFF6F7A70),
                fontSize: 13.5,
                fontWeight: _listening ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
            if (_listening && _heard.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                _heard,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF3E4D40),
                  fontSize: 15,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
            if (!_listening && attempt != null) ...[
              const SizedBox(height: 12),
              _buildResultCard(attempt),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard(_Attempt a) {
    late final Color bg;
    late final Color fg;
    late final IconData icon;
    late final String title;
    late final String body;

    switch (a.verdict) {
      case _Verdict.great:
        bg = const Color(0xFFC8EDE1);
        fg = const Color(0xFF1F5C4A);
        icon = Icons.check_circle_rounded;
        title = 'Excellent! ${a.percent}% match';
        body = 'Wah! Your pronunciation of ${_word.roman} was spot on.';
        break;
      case _Verdict.close:
        bg = const Color(0xFFFCE9A8);
        fg = const Color(0xFF6B4E0B);
        icon = Icons.tips_and_updates_rounded;
        title = 'Almost there — ${a.percent}% match';
        body = 'Listen once more (tap the word) and try again.';
        break;
      case _Verdict.retry:
        bg = const Color(0xFFF8D2E1);
        fg = const Color(0xFF8A2D4F);
        icon = Icons.replay_rounded;
        title = 'Not quite — ${a.percent}% match';
        body = 'Tap the word to hear it, then hold the mic and try again.';
        break;
      case _Verdict.nothing:
        bg = const Color(0xFFF8D2E1);
        fg = const Color(0xFF8A2D4F);
        icon = Icons.mic_off_rounded;
        title = "Didn't catch that";
        body = 'Hold the mic, say the word, and release when finished.';
        break;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(icon, color: fg, size: 26),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: fg,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                if (a.heard.isNotEmpty)
                  Text(
                    'Heard: "${a.heard}"',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: fg.withOpacity(0.85),
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                Text(
                  body,
                  style: TextStyle(color: fg.withOpacity(0.9), fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTipCard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.72),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withOpacity(0.9)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3A4A3B).withOpacity(0.05),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(
            color: Color(0xFF3E4D40),
            fontSize: 13,
            height: 1.4,
          ),
          children: [
            const TextSpan(
              text: 'Tip: ',
              style: TextStyle(
                color: AppColors.forestGreen,
                fontWeight: FontWeight.w800,
              ),
            ),
            TextSpan(text: _word.tip),
          ],
        ),
      ),
    );
  }
}
