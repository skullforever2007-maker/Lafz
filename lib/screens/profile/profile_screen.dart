import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../widgets/painters/architectural_painters.dart';
import '../auth/login_screen.dart';

class ProfileScreenBody extends StatefulWidget {
  final String userName;
  final String userEmail;
  final bool isGuest;

  const ProfileScreenBody({
    super.key,
    required this.userName,
    required this.userEmail,
    required this.isGuest,
  });

  @override
  State<ProfileScreenBody> createState() => _ProfileScreenBodyState();
}

class _ProfileScreenBodyState extends State<ProfileScreenBody> {
  int _selectedDailyGoal = 1; // 0: 10 words, 1: 20 words, 2: 30 words
  bool _romanTransliteration = true;
  bool _dailyShairAlerts = true;

  @override
  Widget build(BuildContext context) {
    final goals = ['10 / day', '20 / day', '30 / day'];
    final initial = widget.userName.isNotEmpty
        ? widget.userName[0].toUpperCase()
        : 'M';

    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: BackgroundWatermarkPainter(),
          ),
        ),
        SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 110),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Sage-Green Profile Header
              ClipRRect(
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
                          size: const Size(200, 140),
                          painter: MosqueSilhouettePainter(
                            color: AppColors.sageLight.withOpacity(0.45),
                          ),
                        ),
                      ),
                      Positioned(
                        left: -24,
                        top: -18,
                        child: CustomPaint(
                          size: const Size(92, 92),
                          painter: LotusFlowerPainter(opacity: 0.75),
                        ),
                      ),
                      Positioned(
                        right: 18,
                        top: 28,
                        child: CustomPaint(
                          size: const Size(74, 74),
                          painter: LotusFlowerPainter(opacity: 0.8),
                        ),
                      ),
                      SafeArea(
                        bottom: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  // Circular Gold-Bordered Avatar
                                  Container(
                                    width: 68,
                                    height: 68,
                                    decoration: BoxDecoration(
                                      color: AppColors.forestGreen,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: AppColors.goldAccent,
                                        width: 2.5,
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      initial,
                                      style: const TextStyle(
                                        color: AppColors.goldAccent,
                                        fontSize: 28,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Flexible(
                                              child: Text(
                                                widget.userName,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 22,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Container(
                                              padding:
                                              const EdgeInsets.symmetric(
                                                horizontal: 9,
                                                vertical: 3,
                                              ),
                                              decoration: BoxDecoration(
                                                color: AppColors.goldAccent,
                                                borderRadius:
                                                BorderRadius.circular(12),
                                              ),
                                              child: const Text(
                                                'LVL 4',
                                                style: TextStyle(
                                                  color: AppColors.forestGreen,
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          widget.userEmail,
                                          style: TextStyle(
                                            color:
                                            Colors.white.withOpacity(0.8),
                                            fontSize: 12.5,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        const Text(
                                          'Rank: Musafir (Traveler)',
                                          style: TextStyle(
                                            color: AppColors.goldBright,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 18),
                              Row(
                                mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Next Rank: Adeeb (Scholar)',
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.88),
                                      fontSize: 11.5,
                                    ),
                                  ),
                                  Text(
                                    '100 XP remaining',
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.88),
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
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
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // 3-Column Metrics Strip
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        icon: Icons.local_fire_department_rounded,
                        iconBg: const Color(0xFFFCE9A8),
                        iconColor: AppColors.goldText,
                        value: '12',
                        label: 'Day Streak',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        icon: Icons.auto_awesome_rounded,
                        iconBg: const Color(0xFFC8EDE1),
                        iconColor: const Color(0xFF28463C),
                        value: '400',
                        label: 'Total XP',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        icon: Icons.menu_book_rounded,
                        iconBg: const Color(0xFFD6DBF9),
                        iconColor: const Color(0xFF282E4A),
                        value: '148',
                        label: 'Lafz Learned',
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Learning Preferences Card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  padding: const EdgeInsets.all(18),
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
                      const Text(
                        'LEARNING PREFERENCES',
                        style: TextStyle(
                          color: AppColors.goldText,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.1,
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Daily Goal Pill Selector
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Daily Goal',
                            style: TextStyle(
                              color: AppColors.textDark,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Row(
                            children: List.generate(goals.length, (index) {
                              final selected = _selectedDailyGoal == index;
                              return Padding(
                                padding:
                                EdgeInsets.only(left: index == 0 ? 0 : 6),
                                child: GestureDetector(
                                  onTap: () => setState(
                                        () => _selectedDailyGoal = index,
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? AppColors.forestGreen
                                          : AppColors.pillInactive,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Text(
                                      goals[index],
                                      style: TextStyle(
                                        color: selected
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

                      const Divider(height: 24, color: AppColors.dividerColor),

                      _buildToggleRow(
                        title: 'Roman Urdu Transliteration',
                        subtitle: 'Show phonetic script under Urdu verses',
                        value: _romanTransliteration,
                        onChanged: (val) =>
                            setState(() => _romanTransliteration = val),
                      ),

                      const Divider(height: 20, color: AppColors.dividerColor),

                      _buildToggleRow(
                        title: 'Daily Shair Reminder',
                        subtitle: 'Morning couplet & flashcard nudge',
                        value: _dailyShairAlerts,
                        onChanged: (val) =>
                            setState(() => _dailyShairAlerts = val),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Account & Sign Out Card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  padding: const EdgeInsets.all(18),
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
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: widget.isGuest
                                  ? const Color(0xFFFCE9A8)
                                  : const Color(0xFFC8EDE1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              widget.isGuest
                                  ? Icons.cloud_off_rounded
                                  : Icons.cloud_done_rounded,
                              color: AppColors.forestGreen,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.isGuest
                                      ? 'Guest Account (Unsynced)'
                                      : 'Cloud Progress Active',
                                  style: const TextStyle(
                                    color: AppColors.textDark,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  widget.isGuest
                                      ? 'Sign in to back up your 12-day streak & decks'
                                      : 'Decks, XP & custom shair saved to your profile',
                                  style: const TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 11.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 46,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute(
                                builder: (_) => const LoginScreen(),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: widget.isGuest
                                ? AppColors.forestGreen
                                : const Color(0xFFF3EFE2),
                            foregroundColor: widget.isGuest
                                ? Colors.white
                                : const Color(0xFF8F3829),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          icon: Icon(
                            widget.isGuest
                                ? Icons.login_rounded
                                : Icons.logout_rounded,
                            size: 19,
                          ),
                          label: Text(
                            widget.isGuest
                                ? 'Sign In / Save Progress'
                                : 'Sign Out',
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String value,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.cardCream,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3A4A3B).withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.textDark,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleRow({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.textDark,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 11.5,
                ),
              ),
            ],
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: AppColors.goldAccent,
          activeTrackColor: AppColors.forestGreen,
          inactiveThumbColor: const Color(0xFF7B857C),
          inactiveTrackColor: AppColors.pillInactive,
        ),
      ],
    );
  }
}