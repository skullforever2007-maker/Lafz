import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../services/urdu_tts_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/painters/architectural_painters.dart';

// Add the Noto Nastaliq Urdu font in pubspec.yaml for the calligraphic look
// shown in the design. If the font is not declared Flutter silently falls
// back to the default Arabic-script font, so nothing breaks.
const String _urduFont = 'NotoNastaliqUrdu';

const Color _cardTop = Color(0xFF2E5E49);
const Color _cardBottom = Color(0xFF52805B);
const Color _gold = Color(0xFFD9B13A);

// ============================================================================
// DATA
// ============================================================================

class VocabCard {
  final String urdu;
  final String roman;
  final String english;
  final String exampleRoman;
  final String exampleEnglish;

  const VocabCard({
    required this.urdu,
    required this.roman,
    required this.english,
    required this.exampleRoman,
    required this.exampleEnglish,
  });
}

const List<VocabCard> kVocabDeck = [
  VocabCard(
    urdu: 'سلام',
    roman: 'Salaam',
    english: 'Peace / Hello',
    exampleRoman: 'Aapko mera salaam.',
    exampleEnglish: 'My greetings to you.',
  ),
  VocabCard(
    urdu: 'دوست',
    roman: 'Dost',
    english: 'Friend',
    exampleRoman: 'Woh mera achha dost hai.',
    exampleEnglish: 'He is my good friend.',
  ),
  VocabCard(
    urdu: 'زندگی',
    roman: 'Zindagi',
    english: 'Life',
    exampleRoman: 'Zindagi bohat khoobsurat hai.',
    exampleEnglish: 'Life is very beautiful.',
  ),
  VocabCard(
    urdu: 'محبت',
    roman: 'Mohabbat',
    english: 'Love',
    exampleRoman: 'Maa ki mohabbat sab se bari hai.',
    exampleEnglish: "A mother's love is the greatest.",
  ),
  VocabCard(
    urdu: 'پانی',
    roman: 'Paani',
    english: 'Water',
    exampleRoman: 'Mujhe ek glass paani chahiye.',
    exampleEnglish: 'I need a glass of water.',
  ),
  VocabCard(
    urdu: 'کتاب',
    roman: 'Kitaab',
    english: 'Book',
    exampleRoman: 'Yeh kitaab bohat dilchasp hai.',
    exampleEnglish: 'This book is very interesting.',
  ),
  VocabCard(
    urdu: 'دل',
    roman: 'Dil',
    english: 'Heart',
    exampleRoman: 'Mera dil khush hai.',
    exampleEnglish: 'My heart is happy.',
  ),
  VocabCard(
    urdu: 'خواب',
    roman: 'Khwaab',
    english: 'Dream',
    exampleRoman: 'Maine kal raat ek khwaab dekha.',
    exampleEnglish: 'I saw a dream last night.',
  ),
  VocabCard(
    urdu: 'وقت',
    roman: 'Waqt',
    english: 'Time',
    exampleRoman: 'Waqt kisi ka intezaar nahi karta.',
    exampleEnglish: 'Time waits for no one.',
  ),
  VocabCard(
    urdu: 'امید',
    roman: 'Umeed',
    english: 'Hope',
    exampleRoman: 'Umeed pe duniya qaim hai.',
    exampleEnglish: 'The world rests on hope.',
  ),
  VocabCard(
    urdu: 'دنیا',
    roman: 'Duniya',
    english: 'World',
    exampleRoman: 'Yeh duniya bohat bari hai.',
    exampleEnglish: 'This world is very big.',
  ),
  VocabCard(
    urdu: 'شکریہ',
    roman: 'Shukriya',
    english: 'Thank you',
    exampleRoman: 'Aapki madad ka bohat shukriya.',
    exampleEnglish: 'Thank you very much for your help.',
  ),
];

enum _Rating { hard, good, easy }

// ============================================================================
// SCREEN
// ============================================================================

class FlashcardsScreenBody extends StatefulWidget {
  /// Called when the back button is pressed (the shell sends the user Home).
  final VoidCallback? onBack;

  const FlashcardsScreenBody({super.key, this.onBack});

  @override
  State<FlashcardsScreenBody> createState() => _FlashcardsScreenBodyState();
}

class _FlashcardsScreenBodyState extends State<FlashcardsScreenBody> {
  late List<VocabCard> _queue;
  int _pos = 0; // pointer into the queue
  int _step = 0; // changes every card -> triggers the slide animation
  int _completed = 0; // cards rated Good / Easy
  int _hard = 0;
  int _good = 0;
  int _easy = 0;
  bool _finished = false;

  int get _total => kVocabDeck.length;

  @override
  void initState() {
    super.initState();
    _queue = List.of(kVocabDeck);
  }

  @override
  void dispose() {
    UrduTtsService.instance.stop();
    super.dispose();
  }

  void _rate(_Rating rating) {
    HapticFeedback.selectionClick();
    UrduTtsService.instance.stop();
    final card = _queue[_pos];

    setState(() {
      switch (rating) {
        case _Rating.hard:
          _hard++;
          _queue.add(card); // comes back at the end of the session
          break;
        case _Rating.good:
          _good++;
          _completed++;
          break;
        case _Rating.easy:
          _easy++;
          _completed++;
          break;
      }

      if (_pos + 1 >= _queue.length) {
        _finished = true;
      } else {
        _pos++;
        _step++;
      }
    });
  }

  void _restart() {
    setState(() {
      _queue = List.of(kVocabDeck);
      _pos = 0;
      _step++;
      _completed = 0;
      _hard = 0;
      _good = 0;
      _easy = 0;
      _finished = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cardNumber = _finished ? _total : math.min(_completed + 1, _total);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: BackgroundWatermarkPainter()),
          ),
          // faint calligraphy watermarks like the design
          Positioned(
            right: 14,
            top: 470,
            child: Text(
              'دوستی',
              style: TextStyle(
                fontFamily: _urduFont,
                fontSize: 38,
                color: AppColors.sageGreen.withOpacity(0.10),
              ),
            ),
          ),
          Positioned(
            left: 12,
            top: 560,
            child: Text(
              'سلام',
              style: TextStyle(
                fontFamily: _urduFont,
                fontSize: 40,
                color: AppColors.sageGreen.withOpacity(0.10),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final cardHeight =
                (constraints.maxHeight * 0.50).clamp(330.0, 440.0).toDouble();

                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 120),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildTopBar(cardNumber),
                      const SizedBox(height: 18),
                      _buildProgressBar(cardNumber / _total),
                      const SizedBox(height: 18),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 320),
                        transitionBuilder: (child, animation) => FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0.08, 0),
                              end: Offset.zero,
                            ).animate(animation),
                            child: child,
                          ),
                        ),
                        child: _finished
                            ? _buildSummary(cardHeight)
                            : _FlipCard(
                          key: ValueKey('card_$_step'),
                          card: _queue[_pos],
                          height: cardHeight,
                        ),
                      ),
                      if (!_finished) ...[
                        const SizedBox(height: 22),
                        const Text(
                          'How well did you know this word?',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF3E4D40),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            _ratingButton(
                              'HARD',
                              const Color(0xFFF8D2E1),
                              const Color(0xFF8A2D4F),
                              _Rating.hard,
                            ),
                            const SizedBox(width: 12),
                            _ratingButton(
                              'GOOD',
                              const Color(0xFFFCE9A8),
                              const Color(0xFF6B4E0B),
                              _Rating.good,
                            ),
                            const SizedBox(width: 12),
                            _ratingButton(
                              'EASY',
                              const Color(0xFFC8EDE1),
                              const Color(0xFF1F5C4A),
                              _Rating.easy,
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------------------------------

  Widget _buildTopBar(int cardNumber) {
    return Row(
      children: [
        Material(
          color: Colors.white,
          shape: const CircleBorder(),
          elevation: 3,
          shadowColor: const Color(0xFF3A4A3B).withOpacity(0.18),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: widget.onBack,
            child: const SizedBox(
              width: 44,
              height: 44,
              child: Icon(
                Icons.chevron_left_rounded,
                color: AppColors.forestGreen,
                size: 28,
              ),
            ),
          ),
        ),
        Expanded(
          child: Column(
            children: [
              const Text(
                'VOCABULARY',
                style: TextStyle(
                  color: Color(0xFF7D8579),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _finished ? 'Session complete' : 'Card $cardNumber of $_total',
                style: const TextStyle(
                  color: AppColors.forestGreen,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 44),
      ],
    );
  }

  Widget _buildProgressBar(double fraction) {
    return Container(
      height: 6,
      decoration: BoxDecoration(
        color: const Color(0xFFE3DCC0),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: fraction),
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeOutCubic,
          builder: (context, value, _) => FractionallySizedBox(
            widthFactor: value.clamp(0.0, 1.0).toDouble(),
            child: Container(
              decoration: BoxDecoration(
                color: _gold,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _ratingButton(String label, Color bg, Color fg, _Rating rating) {
    return Expanded(
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _rate(rating),
          child: SizedBox(
            height: 56,
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  color: fg,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSummary(double height) {
    final xp = _hard * 2 + _good * 5 + _easy * 8;

    Widget stat(String label, int value, Color bg, Color fg) {
      return Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Text(
                '$value',
                style: TextStyle(
                  color: fg,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                label,
                style: TextStyle(
                  color: fg,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      key: const ValueKey('summary'),
      height: height,
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(36),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_cardTop, _cardBottom],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF173B2A).withOpacity(0.28),
            blurRadius: 30,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: const BoxDecoration(
              color: _gold,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_rounded,
              color: AppColors.forestGreen,
              size: 34,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Shabash! Session complete',
            style: TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$_total words reviewed  ·  +$xp XP',
            style: TextStyle(
              color: Colors.white.withOpacity(0.8),
              fontSize: 13.5,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              stat('HARD', _hard, const Color(0xFFF8D2E1),
                  const Color(0xFF8A2D4F)),
              const SizedBox(width: 10),
              stat('GOOD', _good, const Color(0xFFFCE9A8),
                  const Color(0xFF6B4E0B)),
              const SizedBox(width: 10),
              stat('EASY', _easy, const Color(0xFFC8EDE1),
                  const Color(0xFF1F5C4A)),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: ElevatedButton(
                    onPressed: _restart,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _gold,
                      foregroundColor: AppColors.forestGreen,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text(
                      'Study again',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
              if (widget.onBack != null) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: SizedBox(
                    height: 46,
                    child: OutlinedButton(
                      onPressed: widget.onBack,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: BorderSide(color: Colors.white.withOpacity(0.5)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'Back to Home',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// FLIP CARD
// ============================================================================

class _FlipCard extends StatefulWidget {
  final VocabCard card;
  final double height;

  const _FlipCard({super.key, required this.card, required this.height});

  @override
  State<_FlipCard> createState() => _FlipCardState();
}

class _FlipCardState extends State<_FlipCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 480),
  );
  late final Animation<double> _anim =
  CurvedAnimation(parent: _ctrl, curve: Curves.easeInOutCubic);

  bool _showBack = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _toggle() {
    HapticFeedback.lightImpact();
    _showBack = !_showBack;
    _showBack ? _ctrl.forward() : _ctrl.reverse();
  }

  Future<void> _speak() async {
    final ok = await UrduTtsService.instance.speak(
      urdu: widget.card.urdu,
      roman: widget.card.roman,
    );
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Voice playback is not available on this device.'),
          backgroundColor: AppColors.forestGreen,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _toggle,
      child: AnimatedBuilder(
        animation: _anim,
        builder: (context, _) {
          final angle = _anim.value * math.pi;
          final isBack = angle > math.pi / 2;

          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0012)
              ..rotateY(angle),
            child: isBack
                ? Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()..rotateY(math.pi),
              child: _face(_buildBack()),
            )
                : _face(_buildFront()),
          );
        },
      ),
    );
  }

  Widget _face(Widget content) {
    return Container(
      height: widget.height,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(36),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_cardTop, _cardBottom],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF173B2A).withOpacity(0.28),
            blurRadius: 30,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(36),
        child: Stack(
          children: [
            Positioned(
              left: -30,
              top: -30,
              child: CustomPaint(
                size: const Size(112, 112),
                painter: LotusFlowerPainter(opacity: 0.85),
              ),
            ),
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Center(child: content),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _speakerButton() {
    return Material(
      color: _gold,
      shape: const CircleBorder(),
      elevation: 3,
      shadowColor: Colors.black.withOpacity(0.25),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: _speak,
        child: const SizedBox(
          width: 46,
          height: 46,
          child: Icon(
            Icons.volume_up_rounded,
            color: AppColors.forestGreen,
            size: 22,
          ),
        ),
      ),
    );
  }

  Widget _buildFront() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'ROMAN URDU',
          style: TextStyle(
            color: Color(0xFFE2D5A0),
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            letterSpacing: 2.4,
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'Say out the word',
          style: TextStyle(
            color: Colors.white,
            fontSize: 26,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          widget.card.urdu,
          textDirection: TextDirection.rtl,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: _urduFont,
            color: _gold,
            fontSize: 58,
            fontWeight: FontWeight.w600,
            height: 1.75,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Tap to reveal the translation and meaning',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white.withOpacity(0.8),
            fontSize: 13.5,
            fontStyle: FontStyle.italic,
          ),
        ),
        const SizedBox(height: 18),
        _speakerButton(),
      ],
    );
  }

  Widget _buildBack() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'TRANSLATION',
          style: TextStyle(
            color: Color(0xFFE2D5A0),
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            letterSpacing: 2.4,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          widget.card.urdu,
          textDirection: TextDirection.rtl,
          style: const TextStyle(
            fontFamily: _urduFont,
            color: _gold,
            fontSize: 36,
            fontWeight: FontWeight.w600,
            height: 1.7,
          ),
        ),
        Text(
          widget.card.roman,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 30,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '"${widget.card.english}"',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white.withOpacity(0.88),
            fontSize: 17,
            fontStyle: FontStyle.italic,
          ),
        ),
        const SizedBox(height: 14),
        Container(
          width: 56,
          height: 1.5,
          color: Colors.white.withOpacity(0.25),
        ),
        const SizedBox(height: 12),
        Text(
          widget.card.exampleRoman,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          widget.card.exampleEnglish,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white.withOpacity(0.68),
            fontSize: 12.5,
            fontStyle: FontStyle.italic,
          ),
        ),
        const SizedBox(height: 14),
        _speakerButton(),
      ],
    );
  }
}
