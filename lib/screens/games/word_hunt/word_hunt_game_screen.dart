import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../../../theme/app_colors.dart';
import 'word_hunt_data.dart';

const _cream = Color(0xFFF6F0E0);
const _wrongTint = Color(0xFFF6D0CB);
const _pastels = [
  Color(0xFFF8C8DC), // pink
  Color(0xFFFFEFB0), // yellow
  Color(0xFFB8EBDD), // mint
  Color(0xFFD9D8FF), // lavender
  Color(0xFFFFD9A8), // peach
];
const int _hintCost=10;
class WordHuntGameScreen extends StatefulWidget {
  final HuntLevel level;
  const WordHuntGameScreen({super.key, required this.level});

  @override
  State<WordHuntGameScreen> createState() => _WordHuntGameScreenState();
}

class _WordHuntGameScreenState extends State<WordHuntGameScreen> {
  late final HuntGrid _grid;
  final Set<String> _found = {};
  final Map<int, Color> _foundColors = {};
  List<Point<int>> _selection = [];
  Point<int>? _anchor;
  Point<int>? _hintCell;
  bool _wrong = false;
  int _hints = 0;
  int _seconds = 0;
  Timer? _timer;

  int get _size => _grid.size;
  int get _baseXp => widget.level.words.length * 20 + _starsEarned * 10;

  int get _starsEarned => _hints == 0 ? 3 : (_hints <= 2 ? 2 : 1);

  int get _hintPenalty => _hints * _hintCost;

  int get _finalXp => (_baseXp - _hintPenalty).clamp(0, 9999).toInt();
  @override
  void initState() {
    super.initState();
    _grid = HuntGrid.generate(widget.level);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _seconds++);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // ---------- selection ----------
  Point<int> _cellAt(Offset p, double cell) {
    final c = (p.dx / cell).floor().clamp(0, _size - 1).toInt();
    final r = (p.dy / cell).floor().clamp(0, _size - 1).toInt();
    return Point(r, c);
  }

  List<Point<int>> _lineBetween(Point<int> a, Point<int> b) {
    final dr = b.x - a.x;
    final dc = b.y - a.y;
    if (dr == 0 && dc == 0) return [a];
    final straight = dr == 0 || dc == 0 || dr.abs() == dc.abs();
    if (!straight) return _selection; // keep previous valid line
    final steps = max(dr.abs(), dc.abs());
    return [
      for (int i = 0; i <= steps; i++)
        Point(a.x + dr.sign * i, a.y + dc.sign * i),
    ];
  }

  void _onStart(Offset p, double cell) {
    final pt = _cellAt(p, cell);
    setState(() {
      _anchor = pt;
      _selection = [pt];
      _wrong = false;
    });
  }

  void _onUpdate(Offset p, double cell) {
    if (_anchor == null) return;
    final pt = _cellAt(p, cell);
    setState(() => _selection = _lineBetween(_anchor!, pt));
  }

  void _onEnd() {
    if (_selection.length < 2) {
      setState(() {
        _selection = [];
        _anchor = null;
      });
      return;
    }
    final text = _selection.map((p) => _grid.cells[p.x][p.y]).join();
    final reversed = text.split('').reversed.join();

    HuntWord? match;
    for (final w in widget.level.words) {
      if (_found.contains(w.urdu)) continue;
      if (w.urdu == text || w.urdu == reversed) {
        match = w;
        break;
      }
    }

    if (match != null) {
      final color = _pastels[_found.length % _pastels.length];
      setState(() {

        _found.add(match!.urdu);
        for (final p in _selection) {
          _foundColors[p.x * _size + p.y] = color;
        }
        _selection = [];
        _anchor = null;
      });
      if (_found.length == widget.level.words.length) _complete();
    } else {
      setState(() => _wrong = true);
      Future.delayed(const Duration(milliseconds: 350), () {
        if (mounted) {
          setState(() {
            _wrong = false;
            _selection = [];
            _anchor = null;
          });
        }
      });
    }
  }

  // ---------- hint ----------
  void _useHint() {
    if (_hintCell != null) return;//hint already showing
    final remaining =
    widget.level.words.where((w) => !_found.contains(w.urdu)).toList();
    if (remaining.isEmpty) return;
    setState(() {
      _hints++;
      _hintCell = _grid.placements[remaining.first.urdu]!.first;
    });
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _hintCell = null);
    });
  }

  // ---------- completion ----------
  Future<void> _complete() async {
    _timer?.cancel();
    final stars = _starsEarned;
    final base = _baseXp;
    final penalty = _hintPenalty;
    final xp = _finalXp;

    final prev = WordHuntProgress.stars[widget.level.id] ?? 0;
    if (stars > prev) WordHuntProgress.stars[widget.level.id] = stars;
    WordHuntProgress.totalXp += xp;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: _cream,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Text('Well done!',
                style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: AppColors.forestGreen)),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                3,
                    (i) => Icon(
                  i < stars ? Icons.star_rounded : Icons.star_border_rounded,
                  size: 40,
                  color: AppColors.goldAccent,
                ),
              ),
            ),
            const SizedBox(height: 14),
            _xpRow('Level reward', '+$base', AppColors.textDark),
            if (_hints > 0)
              _xpRow('Hints used ($_hints)', '-$penalty', AppColors.errorRed),
            const Divider(height: 20),
            _xpRow('Total', '+$xp XP', AppColors.goldText, bold: true),
            const SizedBox(height: 8),
            Text('Time ${_fmt(_seconds)}',
                style: TextStyle(color: AppColors.textMuted)),
          ],
        ),
        actions: [
          Center(
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.forestGreen,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                padding:
                const EdgeInsets.symmetric(horizontal: 36, vertical: 12),
              ),
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Done'),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
    if (mounted) Navigator.pop(context);
  }

  Widget _xpRow(String label, String value, Color color, {bool bold = false}) {
    final style = TextStyle(
      fontSize: bold ? 20 : 15,
      fontWeight: bold ? FontWeight.bold : FontWeight.w500,
      color: color,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style.copyWith(color: AppColors.textDark)),
          Text(value, style: style),
        ],
      ),
    );
  }

  String _fmt(int s) =>
      '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';

  // ---------- UI ----------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _cream,
      body: Column(
        children: [
          _header(context),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _gridCard(),
                  const SizedBox(height: 20),
                  _wordChips(),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: _useHint,
                    icon: Icon(Icons.lightbulb_outline, color: AppColors.goldText),
                    label: Text('Hint  -$_hintCost XP',
                        style: TextStyle(color: AppColors.goldText)),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: AppColors.goldAccent),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
          16, MediaQuery.of(context).padding.top + 12, 16, 20),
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
          Expanded(
            child: Text(
              'Level ${widget.level.id} · ${widget.level.title}',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${_found.length}/${widget.level.words.length}   ${_fmt(_seconds)}',
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 2),
              Text(
                '$_finalXp XP',
                style: TextStyle(
                    color: AppColors.goldBright, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _gridCard() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
              color: Color(0x14000000), blurRadius: 14, offset: Offset(0, 6)),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final side = constraints.maxWidth;
          final cell = side / _size;
          final fontSize = _size == 4 ? 32.0 : (_size == 6 ? 26.0 : 20.0);

          return GestureDetector(
            onPanStart: (d) => _onStart(d.localPosition, cell),
            onPanUpdate: (d) => _onUpdate(d.localPosition, cell),
            onPanEnd: (_) => _onEnd(),
            child: SizedBox(
              width: side,
              height: side,
              child: Column(
                children: List.generate(_size, (r) {
                  return Expanded(
                    child: Row(
                      children: List.generate(_size, (c) {
                        return Expanded(child: _cell(r, c, fontSize));
                      }),
                    ),
                  );
                }),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _cell(int r, int c, double fontSize) {
    final p = Point(r, c);
    final selected = _selection.contains(p);
    final foundColor = _foundColors[r * _size + c];
    final isHint = _hintCell == p;

    Color bg = Colors.white;
    if (foundColor != null) bg = foundColor;
    if (selected) bg = _wrong ? _wrongTint : AppColors.goldBadgeBg;

    return Container(
      margin: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isHint
              ? AppColors.forestGreen
              : (selected
              ? (_wrong ? AppColors.errorRed : AppColors.goldAccent)
              : AppColors.borderLight),
          width: isHint ? 3 : 1,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        _grid.cells[r][c],
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
          color: AppColors.textDark,
        ),
      ),
    );
  }

  Widget _wordChips() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: widget.level.words.map((w) {
        final done = _found.contains(w.urdu);
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: done ? const Color(0xFFB8EBDD) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.borderLight),
          ),
          child: Text(
            done ? '${w.urdu}  ${w.roman}' : '${w.roman} · ${w.english}',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
              decoration: done ? TextDecoration.lineThrough : null,
            ),
          ),
        );
      }).toList(),
    );
  }
}