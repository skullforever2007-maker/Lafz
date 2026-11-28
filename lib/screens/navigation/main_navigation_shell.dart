import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../home/home_screen.dart';
import '../profile/profile_screen.dart';

class MainNavigationShell extends StatefulWidget {
  final String userName;
  final String userEmail;
  final bool isGuest;

  const MainNavigationShell({
    super.key,
    this.userName = 'Musafir',
    this.userEmail = 'musafir@lafzquest.pk',
    this.isGuest = false,
  });

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  int _selectedNavIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: AppColors.backgroundCream,
      body: IndexedStack(
        index: _selectedNavIndex,
        children: [
          HomeScreenBody(userName: widget.userName),
          _buildPlaceholderTab(
            title: 'LafzQuest Decks',
            subtitle: '24 flashcards due for spaced repetition review',
            icon: Icons.article_rounded,
          ),
          _buildPlaceholderTab(
            title: 'Lab-e-Bayan',
            subtitle: 'Practice Urdu pronunciation & conversational fluency',
            icon: Icons.mic_rounded,
          ),
          _buildPlaceholderTab(
            title: 'Chasma-e-Lafz',
            subtitle: 'Point your camera at Urdu text for instant translation',
            icon: Icons.center_focus_strong_rounded,
          ),
          ProfileScreenBody(
            userName: widget.userName,
            userEmail: widget.userEmail,
            isGuest: widget.isGuest,
          ),
        ],
      ),
      bottomNavigationBar: _buildFloatingBottomNav(),
    );
  }

  Widget _buildPlaceholderTab({
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Container(
          padding: const EdgeInsets.all(24),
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
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.sageGreen.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(icon, color: AppColors.sageGreen, size: 28),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.textDark,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFloatingBottomNav() {
    final navItems = [
      {'icon': Icons.home_outlined, 'activeIcon': Icons.home_rounded, 'label': 'Home'},
      {'icon': Icons.article_outlined, 'activeIcon': Icons.article_rounded, 'label': 'Cards'},
      {'icon': Icons.mic_none_rounded, 'activeIcon': Icons.mic_rounded, 'label': 'Speak'},
      {'icon': Icons.center_focus_weak_rounded, 'activeIcon': Icons.center_focus_strong_rounded, 'label': 'Scan'},
      {'icon': Icons.person_outline_rounded, 'activeIcon': Icons.person_rounded, 'label': 'Profile'},
    ];

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      height: 68,
      decoration: BoxDecoration(
        color: AppColors.sageGreen,
        borderRadius: BorderRadius.circular(34),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF283B2A).withOpacity(0.22),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(navItems.length, (index) {
          final isSelected = _selectedNavIndex == index;
          const activeColor = AppColors.goldAccent;
          const inactiveColor = Color(0xFFC5D5C6);

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _selectedNavIndex = index),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isSelected
                        ? navItems[index]['activeIcon'] as IconData
                        : navItems[index]['icon'] as IconData,
                    color: isSelected ? activeColor : inactiveColor,
                    size: 23,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    navItems[index]['label'] as String,
                    style: TextStyle(
                      color: isSelected ? activeColor : inactiveColor,
                      fontSize: 10.5,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}