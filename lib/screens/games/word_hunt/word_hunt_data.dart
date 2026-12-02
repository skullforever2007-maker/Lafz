import 'dart:math';

enum HuntDifficulty { easy, medium, hard }

extension HuntDifficultyX on HuntDifficulty {
  String get label {
    switch (this) {
      case HuntDifficulty.easy:
        return 'Easy 4×4';
      case HuntDifficulty.medium:
        return 'Medium 6×6';
      case HuntDifficulty.hard:
        return 'Hard 8×8';
    }
  }

  int get size {
    switch (this) {
      case HuntDifficulty.easy:
        return 4;
      case HuntDifficulty.medium:
        return 6;
      case HuntDifficulty.hard:
        return 8;
    }
  }

  /// [rowStep, colStep]. Urdu reads right-to-left, so (0, -1) is "natural".
  List<List<int>> get directions {
    switch (this) {
      case HuntDifficulty.easy:
        return [
          [0, -1],
          [1, 0],
        ];
      case HuntDifficulty.medium:
        return [
          [0, -1],
          [1, 0],
          [1, -1],
          [1, 1],
        ];
      case HuntDifficulty.hard:
        return [
          [0, -1],
          [0, 1],
          [1, 0],
          [-1, 0],
          [1, -1],
          [1, 1],
          [-1, -1],
          [-1, 1],
        ];
    }
  }
}

class HuntWord {
  final String urdu;
  final String roman;
  final String english;
  const HuntWord(this.urdu, this.roman, this.english);

  List<String> get letters => urdu.split('');
}

class HuntLevel {
  final int id;
  final String title;
  final HuntDifficulty difficulty;
  final List<HuntWord> words;
  const HuntLevel(this.id, this.title, this.difficulty, this.words);
}

const List<HuntLevel> huntLevels = [
  HuntLevel(1, 'Feelings', HuntDifficulty.easy, [
    HuntWord('دل', 'Dil', 'Heart'),
    HuntWord('غم', 'Gham', 'Sorrow'),
    HuntWord('خوشی', 'Khushi', 'Joy'),
  ]),
  HuntLevel(2, 'Family', HuntDifficulty.easy, [
    HuntWord('ماں', 'Maan', 'Mother'),
    HuntWord('باپ', 'Baap', 'Father'),
    HuntWord('بہن', 'Behan', 'Sister'),
  ]),
  HuntLevel(3, 'Nature', HuntDifficulty.easy, [
    HuntWord('پھول', 'Phool', 'Flower'),
    HuntWord('دریا', 'Darya', 'River'),
    HuntWord('ہوا', 'Hawa', 'Wind'),
  ]),
  HuntLevel(4, 'Emotions', HuntDifficulty.medium, [
    HuntWord('محبت', 'Mohabbat', 'Love'),
    HuntWord('امید', 'Umeed', 'Hope'),
    HuntWord('خواب', 'Khwab', 'Dream'),
    HuntWord('دوست', 'Dost', 'Friend'),
    HuntWord('زندگی', 'Zindagi', 'Life'),
  ]),
  HuntLevel(5, 'Sky', HuntDifficulty.medium, [
    HuntWord('سورج', 'Sooraj', 'Sun'),
    HuntWord('چاند', 'Chand', 'Moon'),
    HuntWord('ستارہ', 'Sitara', 'Star'),
    HuntWord('پہاڑ', 'Pahaar', 'Mountain'),
    HuntWord('بادل', 'Baadal', 'Cloud'),
  ]),
  HuntLevel(6, 'Poetry', HuntDifficulty.hard, [
    HuntWord('شاعری', 'Shayari', 'Poetry'),
    HuntWord('غزل', 'Ghazal', 'Ghazal'),
    HuntWord('لفظ', 'Lafz', 'Word'),
    HuntWord('کتاب', 'Kitaab', 'Book'),
    HuntWord('قلم', 'Qalam', 'Pen'),
    HuntWord('روشنی', 'Roshni', 'Light'),
  ]),
  HuntLevel(7, 'Deep Words', HuntDifficulty.hard, [
    HuntWord('عشق', 'Ishq', 'Love'),
    HuntWord('وقت', 'Waqt', 'Time'),
    HuntWord('سکون', 'Sukoon', 'Peace'),
    HuntWord('انتظار', 'Intezaar', 'Waiting'),
    HuntWord('خاموشی', 'Khamoshi', 'Silence'),
    HuntWord('دعا', 'Dua', 'Prayer'),
  ]),
];

/// Simple in-memory progress. Later you can save this with shared_preferences.
class WordHuntProgress {
  static final Map<int, int> stars = {};
  static int totalXp = 0;

  static bool isUnlocked(HuntLevel level) {
    final i = huntLevels.indexOf(level);
    if (i <= 0) return true;
    return (stars[huntLevels[i - 1].id] ?? 0) > 0;
  }
}

class HuntGrid {
  final int size;
  final List<List<String>> cells;
  final Map<String, List<Point<int>>> placements; // urdu word -> cells

  HuntGrid(this.size, this.cells, this.placements);

  static const _filler = [
    'ا', 'ب', 'پ', 'ت', 'ج', 'چ', 'ح', 'خ', 'د', 'ر', 'ز', 'س', 'ش',
    'ع', 'غ', 'ف', 'ق', 'ک', 'گ', 'ل', 'م', 'ن', 'و', 'ہ', 'ی', 'ے',
  ];

  factory HuntGrid.generate(HuntLevel level) {
    final size = level.difficulty.size;
    final dirs = level.difficulty.directions;
    final rnd = Random(level.id * 97 + 13);

    final words = [...level.words]
      ..sort((a, b) => b.letters.length.compareTo(a.letters.length));

    for (int attempt = 0; attempt < 300; attempt++) {
      final cells =
      List.generate(size, (_) => List<String?>.filled(size, null));
      final placements = <String, List<Point<int>>>{};
      bool ok = true;

      for (final w in words) {
        if (!_place(cells, size, w.letters, dirs, rnd, placements, w.urdu)) {
          ok = false;
          break;
        }
      }
      if (!ok) continue;

      final filled = List.generate(
        size,
            (r) => List.generate(
          size,
              (c) => cells[r][c] ?? _filler[rnd.nextInt(_filler.length)],
        ),
      );
      return HuntGrid(size, filled, placements);
    }
    throw StateError('Could not generate grid for level ${level.id}');
  }

  static bool _place(
      List<List<String?>> cells,
      int size,
      List<String> letters,
      List<List<int>> dirs,
      Random rnd,
      Map<String, List<Point<int>>> out,
      String key,
      ) {
    for (int t = 0; t < 200; t++) {
      final d = dirs[rnd.nextInt(dirs.length)];
      final r = rnd.nextInt(size);
      final c = rnd.nextInt(size);
      final er = r + d[0] * (letters.length - 1);
      final ec = c + d[1] * (letters.length - 1);
      if (er < 0 || er >= size || ec < 0 || ec >= size) continue;

      bool fits = true;
      for (int i = 0; i < letters.length; i++) {
        final cell = cells[r + d[0] * i][c + d[1] * i];
        if (cell != null && cell != letters[i]) {
          fits = false;
          break;
        }
      }
      if (!fits) continue;

      final pts = <Point<int>>[];
      for (int i = 0; i < letters.length; i++) {
        final rr = r + d[0] * i;
        final cc = c + d[1] * i;
        cells[rr][cc] = letters[i];
        pts.add(Point(rr, cc));
      }
      out[key] = pts;
      return true;
    }
    return false;
  }
}