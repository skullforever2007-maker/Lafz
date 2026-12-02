import 'package:flutter/material.dart';
import '../../../theme/app_colors.dart';
import 'word_hunt_data.dart';
import 'word_hunt_game_screen.dart';

const _cream = Color(0xFFF6F0E0);

class WordHuntLevelsScreen extends StatefulWidget {
  const WordHuntLevelsScreen({super.key});

  @override
  State<WordHuntLevelsScreen> createState() => _WordHuntLevelsScreenState();
}

class _WordHuntLevelsScreenState extends State<WordHuntLevelsScreen> {
  HuntDifficulty _selected = HuntDifficulty.easy;

  Future<void> _openLevel(HuntLevel level) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => WordHuntGameScreen(level: level)),
    );
    if (mounted) setState(() {}); // refresh stars and locks
  }

  @override
  Widget build(BuildContext context) {
    final levels =
    huntLevels.where((l) => l.difficulty == _selected).toList();

    return Scaffold(
      backgroundColor: _cream,
      body: Column(
        children: [
          _buildHeader(context),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Row(
              children: HuntDifficulty.values.map((d) {
                final active = d == _selected;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => _selected = d),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: active ? AppColors.forestGreen : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: active
                              ? AppColors.forestGreen
                              : AppColors.borderLight,
                        ),
                      ),
                      child: Text(
                        d.label,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: active ? Colors.white : AppColors.textDark,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(20),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 0.95,
              ),
              itemCount: levels.length,
              itemBuilder: (context, i) => _levelCard(levels[i]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: Text(
              'Finish a level to unlock the next one',
              style: TextStyle(fontSize: 13, color: AppColors.textMuted),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
          16, MediaQuery.of(context).padding.top + 12, 16, 24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.forestGreen, AppColors.sageGreen],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: () => Navigator.pop(context),
            child: const CircleAvatar(
              radius: 20,
              backgroundColor: Colors.white24,
              child: Icon(Icons.arrow_back, color: Colors.white),
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Text(
              'Word Hunt',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.goldBadgeBg,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              '${WordHuntProgress.totalXp} XP',
              style: TextStyle(
                color: AppColors.goldText,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _levelCard(HuntLevel level) {
    final unlocked = WordHuntProgress.isUnlocked(level);
    final stars = WordHuntProgress.stars[level.id] ?? 0;
    final isCurrent = unlocked && stars == 0;

    return GestureDetector(
      onTap: unlocked ? () => _openLevel(level) : null,
      child: Container(
        decoration: BoxDecoration(
          color: unlocked ? Colors.white : AppColors.borderLight,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isCurrent ? AppColors.goldAccent : AppColors.borderLight,
            width: isCurrent ? 2.5 : 1,
          ),
          boxShadow: unlocked
              ? const [
            BoxShadow(
              color: Color(0x14000000),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ]
              : null,
        ),
        child: unlocked
            ? Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${level.id}',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: AppColors.forestGreen,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              level.title,
              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                3,
                    (i) => Icon(
                  i < stars ? Icons.star_rounded : Icons.star_border_rounded,
                  size: 18,
                  color: AppColors.goldAccent,
                ),
              ),
            ),
          ],
        )
            : Center(
          child: Icon(Icons.lock_outline,
              size: 28, color: AppColors.textMuted),
        ),
      ),
    );
  }
}