import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const LafzApp());
}

class LafzApp extends StatelessWidget {
  const LafzApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LafzQuest',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF3F0E4),
        fontFamily: 'sans-serif',
      ),
      home: const LoginScreen(),
    );
  }
}

// ============================================================================
// 1. LOGIN & SIGN-UP SCREEN
// ============================================================================

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isSignUp = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submitAuth() {
    if (_formKey.currentState!.validate()) {
      final enteredName = _isSignUp && _nameController.text.trim().isNotEmpty
          ? _nameController.text.trim()
          : _emailController.text.split('@').first;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => MainNavigationShell(
            userName: enteredName,
            userEmail: _emailController.text.trim(),
            isGuest: false,
          ),
        ),
      );
    }
  }

  void _continueAsGuest() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => const MainNavigationShell(
          userName: 'Musafir',
          userEmail: 'Guest Session · Local Progress',
          isGuest: true,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F0E4),
      body: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: BackgroundWatermarkPainter(),
            ),
          ),
          SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Sage-Green Architectural Header
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(36),
                    bottomRight: Radius.circular(36),
                  ),
                  child: Container(
                    color: const Color(0xFF567558),
                    child: Stack(
                      children: [
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: CustomPaint(
                            size: const Size(220, 155),
                            painter: MosqueSilhouettePainter(
                              color: const Color(0xFF6A8A6C).withOpacity(0.45),
                            ),
                          ),
                        ),
                        Positioned(
                          left: -24,
                          top: -18,
                          child: CustomPaint(
                            size: const Size(98, 98),
                            painter: LotusFlowerPainter(opacity: 0.75),
                          ),
                        ),
                        Positioned(
                          right: 20,
                          bottom: 16,
                          child: CustomPaint(
                            size: const Size(84, 84),
                            painter: LotusFlowerPainter(opacity: 0.85),
                          ),
                        ),
                        Positioned(
                          left: 110,
                          top: 34,
                          child: Text(
                            'خوش آمدید',
                            style: TextStyle(
                              fontSize: 28,
                              color: const Color(0xFF8AA88B).withOpacity(0.48),
                            ),
                          ),
                        ),
                        SafeArea(
                          bottom: false,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(24, 34, 24, 32),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF173B2A),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Text(
                                    'URDU · POETRY · MASTERY',
                                    style: TextStyle(
                                      color: Color(0xFFEBC94C),
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.1,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 14),
                                const Text(
                                  'LafzQuest',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 32,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.4,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Begin your journey through classical shairi, spoken fluency, and daily vocabulary.',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.85),
                                    fontSize: 13.5,
                                    height: 1.4,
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

                const SizedBox(height: 22),

                // Main Cream Auth Card
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFCFBF7),
                      borderRadius: BorderRadius.circular(26),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF3A4A3B).withOpacity(0.07),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Sign In / Sign Up Pill Switcher
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEAECE4),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _buildAuthTabButton(
                                    label: 'Sign In',
                                    selected: !_isSignUp,
                                    onTap: () =>
                                        setState(() => _isSignUp = false),
                                  ),
                                ),
                                Expanded(
                                  child: _buildAuthTabButton(
                                    label: 'Create Account',
                                    selected: _isSignUp,
                                    onTap: () =>
                                        setState(() => _isSignUp = true),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 20),

                          if (_isSignUp) ...[
                            _buildFieldLabel('FULL NAME'),
                            const SizedBox(height: 6),
                            TextFormField(
                              controller: _nameController,
                              textCapitalization: TextCapitalization.words,
                              decoration: _inputDecoration(
                                hint: 'e.g. Ayesha Khan',
                                icon: Icons.person_outline_rounded,
                              ),
                              validator: (val) {
                                if (_isSignUp &&
                                    (val == null || val.trim().isEmpty)) {
                                  return 'Please enter your name';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),
                          ],

                          _buildFieldLabel('EMAIL ADDRESS'),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: _inputDecoration(
                              hint: 'musafir@lafzquest.pk',
                              icon: Icons.mail_outline_rounded,
                            ),
                            validator: (val) {
                              if (val == null ||
                                  val.trim().isEmpty ||
                                  !val.contains('@')) {
                                return 'Enter a valid email address';
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 14),

                          _buildFieldLabel('PASSWORD'),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            decoration: _inputDecoration(
                              hint: '••••••••',
                              icon: Icons.lock_outline_rounded,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: const Color(0xFF6B756C),
                                  size: 20,
                                ),
                                onPressed: () => setState(
                                      () => _obscurePassword = !_obscurePassword,
                                ),
                              ),
                            ),
                            validator: (val) {
                              if (val == null || val.length < 6) {
                                return 'Password must be at least 6 characters';
                              }
                              return null;
                            },
                          ),

                          if (!_isSignUp) ...[
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Password reset link sent to your email.',
                                      ),
                                      backgroundColor: Color(0xFF173B2A),
                                    ),
                                  );
                                },
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  minimumSize: const Size(0, 30),
                                  tapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: const Text(
                                  'Forgot password?',
                                  style: TextStyle(
                                    color: Color(0xFF9C7D32),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ],

                          const SizedBox(height: 18),

                          // Primary Forest Green Action Button
                          SizedBox(
                            height: 52,
                            child: ElevatedButton(
                              onPressed: _submitAuth,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF173B2A),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    _isSignUp
                                        ? 'Start Your Journey'
                                        : 'Enter Mehfil',
                                    style: const TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Icon(
                                    Icons.arrow_forward_rounded,
                                    color: Color(0xFFEBC94C),
                                    size: 20,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // Guest Access Pill Button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: OutlinedButton(
                    onPressed: _continueAsGuest,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: const Color(0xFFFCFBF7).withOpacity(0.75),
                      side: const BorderSide(
                        color: Color(0xFFC5CEBE),
                        width: 1.2,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.explore_outlined,
                          color: Color(0xFF567558),
                          size: 19,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Continue as Guest (Musafir)',
                          style: TextStyle(
                            color: Color(0xFF2D3E2F),
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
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
      ),
    );
  }

  Widget _buildAuthTabButton({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF173B2A) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : const Color(0xFF4B574C),
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: Color(0xFF9C7D32),
        fontSize: 10.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.0,
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: Color(0xFFA3A69E),
        fontSize: 13.5,
      ),
      prefixIcon: Icon(icon, color: const Color(0xFF567558), size: 20),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: const Color(0xFFF6F4EC),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFE3E0D3), width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFF567558), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFB84A39), width: 1.2),
      ),
    );
  }
}

// ============================================================================
// 2. MAIN NAVIGATION SHELL (CONNECTS HOME & PROFILE)
// ============================================================================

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
      backgroundColor: const Color(0xFFF3F0E4),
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
            color: const Color(0xFFFCFBF7),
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
                  color: const Color(0xFF567558).withOpacity(0.14),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(icon, color: const Color(0xFF567558), size: 28),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF1D241E),
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF81847E),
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
        color: const Color(0xFF567558),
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
          const activeColor = Color(0xFFEBC94C);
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

// ============================================================================
// 3. HOME SCREEN BODY
// ============================================================================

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
              color: const Color(0xFF567558).withOpacity(0.14),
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
                child: _buildWordQuestBanner(),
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
        color: const Color(0xFF567558),
        child: Stack(
          children: [
            Positioned(
              right: 0,
              bottom: 0,
              child: CustomPaint(
                size: const Size(210, 145),
                painter: MosqueSilhouettePainter(
                  color: const Color(0xFF6A8A6C).withOpacity(0.45),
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
                  color: const Color(0xFF8AA88B).withOpacity(0.45),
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
                  color: const Color(0xFF8AA88B).withOpacity(0.45),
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
                        color: const Color(0xFF3E5940),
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
                                Color(0xFFF3D14E),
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
                          color: const Color(0xFF8AA88B).withOpacity(0.75),
                          width: 1.2,
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.local_fire_department_outlined,
                            color: Color(0xFFEBC94C),
                            size: 17,
                          ),
                          SizedBox(width: 6),
                          Text(
                            '12',
                            style: TextStyle(
                              color: Color(0xFFEBC94C),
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
        color: const Color(0xFFFCFBF7),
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
                  color: Color(0xFF9C7D32),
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
                              ? const Color(0xFF173B2A)
                              : const Color(0xFFE4E9E2),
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
        color: const Color(0xFFFCFBF7),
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
                    color: const Color(0xFFF9E9B5),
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
              color: Color(0xFF1D241E),
              fontSize: 16.5,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            style: const TextStyle(
              color: Color(0xFF81847E),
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
                          color: const Color(0xFF173B2A),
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
                          color: const Color(0xFF173B2A),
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

// ============================================================================
// 4. PROFILE SCREEN BODY
// ============================================================================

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
                  color: const Color(0xFF567558),
                  child: Stack(
                    children: [
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: CustomPaint(
                          size: const Size(200, 140),
                          painter: MosqueSilhouettePainter(
                            color: const Color(0xFF6A8A6C).withOpacity(0.45),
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
                                      color: const Color(0xFF173B2A),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: const Color(0xFFEBC94C),
                                        width: 2.5,
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      initial,
                                      style: const TextStyle(
                                        color: Color(0xFFEBC94C),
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
                                                color: const Color(0xFFEBC94C),
                                                borderRadius:
                                                BorderRadius.circular(12),
                                              ),
                                              child: const Text(
                                                'LVL 4',
                                                style: TextStyle(
                                                  color: Color(0xFF173B2A),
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
                                            color: Color(0xFFF3D14E),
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
                                  color: const Color(0xFF3E5940),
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
                                          Color(0xFFF3D14E),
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
                        iconColor: const Color(0xFF9C7D32),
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
                    color: const Color(0xFFFCFBF7),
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
                          color: Color(0xFF9C7D32),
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
                              color: Color(0xFF1D241E),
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
                                          ? const Color(0xFF173B2A)
                                          : const Color(0xFFE4E9E2),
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

                      const Divider(height: 24, color: Color(0xFFECE9DD)),

                      _buildToggleRow(
                        title: 'Roman Urdu Transliteration',
                        subtitle: 'Show phonetic script under Urdu verses',
                        value: _romanTransliteration,
                        onChanged: (val) =>
                            setState(() => _romanTransliteration = val),
                      ),

                      const Divider(height: 20, color: Color(0xFFECE9DD)),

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
                    color: const Color(0xFFFCFBF7),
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
                              color: const Color(0xFF173B2A),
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
                                    color: Color(0xFF1D241E),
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
                                    color: Color(0xFF81847E),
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
                                ? const Color(0xFF173B2A)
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
        color: const Color(0xFFFCFBF7),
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
              color: Color(0xFF1D241E),
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF81847E),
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
                  color: Color(0xFF1D241E),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  color: Color(0xFF81847E),
                  fontSize: 11.5,
                ),
              ),
            ],
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: const Color(0xFFEBC94C),
          activeTrackColor: const Color(0xFF173B2A),
          inactiveThumbColor: const Color(0xFF7B857C),
          inactiveTrackColor: const Color(0xFFE4E9E2),
        ),
      ],
    );
  }
}

// ============================================================================
// 5. SHARED VECTOR CUSTOM PAINTERS
// ============================================================================

class LotusFlowerPainter extends CustomPainter {
  final double opacity;

  LotusFlowerPainter({this.opacity = 0.85});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width * 0.48;
    final innerRadius = size.width * 0.36;

    final backPetalPaint = Paint()
      ..color = const Color(0xFF9FB89E).withOpacity(opacity * 0.75)
      ..style = PaintingStyle.fill;

    for (int i = 0; i < 12; i++) {
      final angle = (i * 2 * math.pi / 12) + (math.pi / 12);
      _drawPetal(
        canvas,
        center,
        outerRadius,
        size.width * 0.14,
        angle,
        backPetalPaint,
      );
    }

    final frontPetalPaint = Paint()
      ..color = const Color(0xFFEAE7DA).withOpacity(opacity)
      ..style = PaintingStyle.fill;

    for (int i = 0; i < 12; i++) {
      final angle = i * 2 * math.pi / 12;
      _drawPetal(
        canvas,
        center,
        innerRadius,
        size.width * 0.13,
        angle,
        frontPetalPaint,
      );
    }

    final centerPaint = Paint()
      ..color = const Color(0xFFD8BA48).withOpacity(opacity)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, size.width * 0.08, centerPaint);
  }

  void _drawPetal(
      Canvas canvas,
      Offset center,
      double length,
      double width,
      double angle,
      Paint paint,
      ) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);

    final path = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(width, length * 0.55, 0, length)
      ..quadraticBezierTo(-width, length * 0.55, 0, 0)
      ..close();

    canvas.drawPath(path, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class MosqueSilhouettePainter extends CustomPainter {
  final Color color;

  MosqueSilhouettePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    final base = size.height;

    final m1X = size.width * 0.25;
    path.addRect(Rect.fromLTWH(m1X, base * 0.25, 10, base * 0.75));
    path.addOval(
      Rect.fromCircle(center: Offset(m1X + 5, base * 0.24), radius: 6),
    );
    path.addRect(Rect.fromLTWH(m1X + 4, base * 0.12, 2, base * 0.12));

    final domeCenterX = size.width * 0.58;
    final domeBaseY = base * 0.58;
    final domePath = Path()
      ..moveTo(domeCenterX - 38, domeBaseY)
      ..cubicTo(
        domeCenterX - 42,
        domeBaseY - 35,
        domeCenterX - 10,
        domeBaseY - 48,
        domeCenterX,
        domeBaseY - 62,
      )
      ..cubicTo(
        domeCenterX + 10,
        domeBaseY - 48,
        domeCenterX + 42,
        domeBaseY - 35,
        domeCenterX + 38,
        domeBaseY,
      )
      ..close();
    path.addPath(domePath, Offset.zero);
    path.addRect(Rect.fromLTWH(domeCenterX - 1.2, domeBaseY - 76, 2.4, 16));
    path.addRect(
      Rect.fromLTWH(domeCenterX - 42, domeBaseY, 84, base - domeBaseY),
    );

    final m2X = size.width * 0.86;
    path.addRect(Rect.fromLTWH(m2X, base * 0.22, 11, base * 0.78));
    path.addOval(
      Rect.fromCircle(center: Offset(m2X + 5.5, base * 0.21), radius: 6.5),
    );
    path.addRect(Rect.fromLTWH(m2X + 4.5, base * 0.08, 2, base * 0.13));

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class BackgroundWatermarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFE3DEC9).withOpacity(0.55)
      ..style = PaintingStyle.fill;

    canvas.drawRect(
      Rect.fromLTWH(28, size.height - 220, 14, 220),
      paint,
    );
    canvas.drawCircle(Offset(35, size.height - 224), 8, paint);

    canvas.drawRect(
      Rect.fromLTWH(size.width - 44, size.height - 250, 16, 250),
      paint,
    );
    canvas.drawCircle(Offset(size.width - 36, size.height - 255), 9, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}