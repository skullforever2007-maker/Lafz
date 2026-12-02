import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../widgets/painters/architectural_painters.dart';
import '../games/word_hunt/word_hunt_levels_screen.dart';

class HomeScreenBody extends StatefulWidget {
  final String userName;

  const HomeScreenBody({super.key, required this.userName});

  @override
  State<HomeScreenBody> createState() => _HomeScreenBodyState();
}

class _HomeScreenBodyState extends State<HomeScreenBody> {
  int _selectedMoodIndex = 0;

  final _shairList = [
    {
      'mood': 'Calm',
      'line1': 'رنج سے خوگر ہوا انساں تو مٹ جاتا ہے رنج',
      'line2': 'مشکلیں مجھ پر پڑیں اتنی کہ آساں ہو گئیں',
      'author': 'Mirza Ghalib · Sukoon',
      'translation': '"Pain fades once it becomes familiar"',
    },
    {
      'mood': 'Joy',
      'line1': 'ہزاروں خواہشیں ایسی کہ ہر خواہش پہ دم نکلے',
      'line2': 'بہت نکلے مرے ارمان لیکن پھر بھی کم نکلے',
      'author': 'Mirza Ghalib · Khushi',
      'translation': '"Thousands of desires, each worth dying for"',
    },
    {
      'mood': 'Custom',
      'line1': 'ستاروں سے آگے جہاں اور بھی ہیں',
      'line2': 'ابھی عشق کے امتحاں اور بھی ہیں',
      'author': 'Allama Iqbal · Parwaaz',
      'translation': '"Beyond the stars, there are still more worlds"',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final currentShair = _shairList[_selectedMoodIndex];

    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: BackgroundWatermarkPainter(),
          ),
        ),
        Positioned(
          left: -6,
          top: 255,
          child: Text(
            'ورق',
            style: TextStyle(
              fontSize: 34,
              color: AppColors.sageGreen.withOpacity(0.14),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 110),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildDailyShairCard(currentShair),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildFeatureGrid(),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GestureDetector(
                  onTap:(){
                    Navigator.push(
                      context,MaterialPageRoute(
                      builder:(_) => const WordHuntLevelsScreen(),
                    ),
                    );
                  },
                  child: _buildWordQuestBanner(),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return ClipRRect(
      borderRadius: const BorderRadius.only(
        bottomLeft: Radius.circular(32),
        bottomRight: Radius.circular(32),
      ),
      child: Container(
        color: AppColors.sageGreen,
        child: Stack(
          children: [
            Positioned(
              right: 0,
              bottom: 0,
              child: CustomPaint(
                size: const Size(210, 145),
                painter: MosqueSilhouettePainter(
                  color: AppColors.sageLight.withOpacity(0.45),
                ),
              ),
            ),
            Positioned(
              left: -24,
              top: -18,
              child: CustomPaint(
                size: const Size(95, 95),
                painter: LotusFlowerPainter(opacity: 0.75),
              ),
            ),
            Positioned(
              right: 18,
              bottom: 14,
              child: CustomPaint(
                size: const Size(86, 86),
                painter: LotusFlowerPainter(opacity: 0.85),
              ),
            ),
            Positioned(
              left: 92,
              top: 26,
              child: Text(
                'لفظ',
                style: TextStyle(
                  fontSize: 28,
                  color: AppColors.sageMuted.withOpacity(0.45),
                ),
              ),
            ),
            Positioned(
              left: 155,
              bottom: 12,
              child: Text(
                'دوست',
                style: TextStyle(
                  fontSize: 30,
                  color: AppColors.sageMuted.withOpacity(0.45),
                ),
              ),
            ),
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 26, 20, 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Assalam-o-Alaikum',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Ready for your daily word, ${widget.userName}?',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.82),
                        fontSize: 13.5,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Level 4 · Musafir (Traveler)',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          '400/500 XP',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.85),
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    Container(
                      height: 8,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.trackDarkGreen,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: 0.80,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(99),
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFF5AB887),
                                Color(0xFF9AC965),
                                AppColors.goldBright,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF4C6A4E).withOpacity(0.6),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: AppColors.sageMuted.withOpacity(0.75),
                          width: 1.2,
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.local_fire_department_outlined,
                            color: AppColors.goldAccent,
                            size: 17,
                          ),
                          SizedBox(width: 6),
                          Text(
                            '12',
                            style: TextStyle(
                              color: AppColors.goldAccent,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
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

  Widget _buildDailyShairCard(Map<String, String> shair) {
    final moods = ['Calm', 'Joy', 'Custom'];

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        color: AppColors.cardCream,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3A4A3B).withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'DAILY SHAIR',
                style: TextStyle(
                  color: AppColors.goldText,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                ),
              ),
              Row(
                children: List.generate(moods.length, (index) {
                  final isSelected = _selectedMoodIndex == index;
                  return Padding(
                    padding: EdgeInsets.only(left: index == 0 ? 0 : 6),
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedMoodIndex = index),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.forestGreen
                              : AppColors.pillInactive,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          moods[index],
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : const Color(0xFF3E4D40),
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            shair['line1']!,
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: const TextStyle(
              color: Color(0xFF1E261F),
              fontSize: 18.5,
              fontWeight: FontWeight.w600,
              height: 1.75,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            shair['line2']!,
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: const TextStyle(
              color: Color(0xFF1E261F),
              fontSize: 18.5,
              fontWeight: FontWeight.w600,
              height: 1.75,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                shair['author']!,
                style: const TextStyle(
                  color: Color(0xFF8C887E),
                  fontSize: 10.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Flexible(
                child: Text(
                  shair['translation']!,
                  textAlign: TextAlign.right,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF9C8960),
                    fontSize: 10.5,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureGrid() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildFeatureCard(
                iconBg: const Color(0xFFF6D6E1),
                iconWidget: const Icon(
                  Icons.article_outlined,
                  color: Color(0xFF3E3538),
                  size: 22,
                ),
                badgeText: '24 due',
                title: 'LafzQuest',
                subtitle: 'Spaced repetition',
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _buildFeatureCard(
                iconBg: const Color(0xFFC8EDE1),
                iconWidget: const Icon(
                  Icons.mic_none_rounded,
                  color: Color(0xFF28463C),
                  size: 23,
                ),
                title: 'Lab-e-Bayan',
                subtitle: 'Speech',
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _buildFeatureCard(
                iconBg: const Color(0xFFFCE9A8),
                iconWidget: const Icon(
                  Icons.center_focus_weak_rounded,
                  color: Color(0xFF473E23),
                  size: 22,
                ),
                title: 'Chasma-e-Lafz',
                subtitle: 'OCR text recognition',
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _buildFeatureCard(
                iconBg: const Color(0xFFD6DBF9),
                iconWidget: const SizedBox(
                  width: 26,
                  height: 26,
                  child: Stack(
                    children: [
                      Positioned(
                        right: 1,
                        top: 0,
                        child: Text(
                          'A',
                          style: TextStyle(
                            color: Color(0xFF282E4A),
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        bottom: -1,
                        child: Text(
                          'ب',
                          style: TextStyle(
                            color: Color(0xFF282E4A),
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                title: 'Rasm-e-Roman',
                subtitle: 'Urdu · Roman · English',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFeatureCard({
    required Color iconBg,
    required Widget iconWidget,
    String? badgeText,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardCream,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3A4A3B).withOpacity(0.05),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: iconWidget,
              ),
              if (badgeText != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.goldBadgeBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    badgeText,
                    style: const TextStyle(
                      color: Color(0xFF7D5F14),
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textDark,
              fontSize: 16.5,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 11.5,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWordQuestBanner() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Color(0xFFE2C044),
              Color(0xFFD5B032),
              Color(0xFFC59C22),
            ],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              right: 45,
              bottom: 0,
              child: CustomPaint(
                size: const Size(150, 95),
                painter: MosqueSilhouettePainter(
                  color: const Color(0xFFB38B18).withOpacity(0.35),
                ),
              ),
            ),
            Positioned(
              right: 88,
              top: -16,
              child: CustomPaint(
                size: const Size(58, 58),
                painter: LotusFlowerPainter(opacity: 0.7),
              ),
            ),
            Positioned(
              right: 115,
              top: 28,
              child: Transform.rotate(
                angle: -math.pi / 2.2,
                child: Text(
                  'کھیل',
                  style: TextStyle(
                    fontSize: 28,
                    color: const Color(0xFF9E7914).withOpacity(0.28),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 18, 16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'GAMES & ADVENTURE',
                          style: TextStyle(
                            color: Color(0xFF634F10),
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.0,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Word Quest',
                          style: TextStyle(
                            color: Color(0xFF1D2419),
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Match, spell & earn XP',
                          style: TextStyle(
                            color: Color(0xFF3E3614),
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            _buildGameModeChip('Match'),
                            const SizedBox(width: 6),
                            _buildGameModeChip('Spell'),
                            const SizedBox(width: 6),
                            _buildGameModeChip('Speak'),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: AppColors.forestGreen,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.18),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.forestGreen,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          '+50 XP',
                          style: TextStyle(
                            color: Color(0xFFF7EBC0),
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGameModeChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFF8ECC2),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Color(0xFF3B3212),
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}