import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'games_extra2.dart';
import 'main.dart' show MenuScreen;
import 'sound.dart';

// ---------------------------------------------------------------------------
// Games hub
// ---------------------------------------------------------------------------

class GamesHub extends StatefulWidget {
  const GamesHub({super.key});

  @override
  State<GamesHub> createState() => _GamesHubState();
}

class _GamesHubState extends State<GamesHub> {
  Map<String, int> _best = <String, int>{};
  bool _soundOn = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _soundOn = prefs.getBool('sound_enabled') ?? true;
      _best = <String, int>{
        'shooting': prefs.getInt('best_score') ?? 0,
        'snake': prefs.getInt('best_snake') ?? 0,
        'brick': prefs.getInt('best_brick') ?? 0,
        'star': prefs.getInt('best_star') ?? 0,
        'flappy': prefs.getInt('best_flappy') ?? 0,
        'memory': prefs.getInt('best_memory') ?? 0,
        'aim': prefs.getInt('best_aim') ?? 0,
        'racing': prefs.getInt('best_racing') ?? 0,
        'g2048': prefs.getInt('best_2048') ?? 0,
        'ttt': prefs.getInt('best_ttt') ?? 0,
      };
    });
  }

  Future<void> _open(Widget screen) async {
    SoundFx.instance.play('click');
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              Color(0xFF0B1030),
              Color(0xFF050816),
              Color(0xFF12082B),
            ],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
            children: <Widget>[
              const Text(
                'WAFA GAMES',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                  color: Color(0xFF38BDF8),
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'মজার গেমের কালেকশন — যেকোনো একটা বেছে নাও!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: Colors.white70),
              ),
              const SizedBox(height: 14),
              Center(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final next = !_soundOn;
                    await SoundFx.instance.setEnabled(next);
                    if (!mounted) return;
                    setState(() => _soundOn = next);
                    if (next) SoundFx.instance.play('click');
                  },
                  icon: Icon(_soundOn ? Icons.volume_up : Icons.volume_off),
                  label: Text(_soundOn ? 'সাউন্ড চালু' : 'সাউন্ড বন্ধ'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: BorderSide(
                        color: Colors.white.withValues(alpha: 0.35)),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              _GameCard(
                emoji: '🚀',
                title: 'WAFA Shooting',
                subtitle: 'মহাকাশ যুদ্ধ — শত্রু জাহাজ ধ্বংস করো',
                best: _best['shooting'] ?? 0,
                color: const Color(0xFF0284C7),
                onTap: () => _open(const MenuScreen()),
              ),
              _GameCard(
                emoji: '🐍',
                title: 'সাপের খেলা',
                subtitle: 'খাবার খাও, লম্বা হও — দেয়ালে লাগলেই শেষ',
                best: _best['snake'] ?? 0,
                color: const Color(0xFF16A34A),
                onTap: () => _open(const SnakeScreen()),
              ),
              _GameCard(
                emoji: '🧱',
                title: 'ইট ভাঙা',
                subtitle: 'প্যাডেল দিয়ে বল ঠেকাও, সব ইট ভাঙো',
                best: _best['brick'] ?? 0,
                color: const Color(0xFFEA580C),
                onTap: () => _open(const BrickScreen()),
              ),
              _GameCard(
                emoji: '⭐',
                title: 'তারা ধরো',
                subtitle: 'ঝুড়ি দিয়ে তারা ধরো — বোমা এড়িয়ে চলো',
                best: _best['star'] ?? 0,
                color: const Color(0xFFCA8A04),
                onTap: () => _open(const StarCatchScreen()),
              ),
              _GameCard(
                emoji: '🐦',
                title: 'উড়ন্ত পাখি',
                subtitle: 'ট্যাপ করে পাইপের ফাঁক দিয়ে ওড়াও',
                best: _best['flappy'] ?? 0,
                color: const Color(0xFF38BDF8),
                onTap: () => _open(const FlappyScreen()),
              ),
              _GameCard(
                emoji: '🧠',
                title: 'মেমোরি ম্যাচ',
                subtitle: 'একই রকম কার্ড জোড়া মেলাও',
                best: _best['memory'] ?? 0,
                color: const Color(0xFFA78BFA),
                onTap: () => _open(const MemoryScreen()),
              ),
              _GameCard(
                emoji: '🎯',
                title: 'নিশানা',
                subtitle: '৩০ সেকেন্ডে যত বেশি টার্গেট মারো',
                best: _best['aim'] ?? 0,
                color: const Color(0xFFF87171),
                onTap: () => _open(const AimScreen()),
              ),
              _GameCard(
                emoji: '🏎️',
                title: 'রেসিং',
                subtitle: 'ট্রাফিক এড়িয়ে যত দূর যাও',
                best: _best['racing'] ?? 0,
                color: const Color(0xFF34D399),
                onTap: () => _open(const RacingScreen()),
              ),
              _GameCard(
                emoji: '🧩',
                title: '২০৪৮',
                subtitle: 'সংখ্যা মিলিয়ে ২০৪৮ বানাও',
                best: _best['g2048'] ?? 0,
                color: const Color(0xFFF59E0B),
                onTap: () => _open(const Game2048Screen()),
              ),
              _GameCard(
                emoji: '❌',
                title: 'টিক ট্যাক টো',
                subtitle: 'AI-এর বিরুদ্ধে খেলো',
                best: _best['ttt'] ?? 0,
                color: const Color(0xFFF472B6),
                onTap: () => _open(const TicTacToeScreen()),
              ),
              const SizedBox(height: 16),
              const Text(
                'Mehedi364 • WAFA ZONE',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: Colors.white54),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GameCard extends StatelessWidget {
  const _GameCard({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.best,
    required this.color,
    required this.onTap,
  });

  final String emoji;
  final String title;
  final String subtitle;
  final int best;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: color.withValues(alpha: 0.5)),
            ),
            child: Row(
              children: <Widget>[
                Text(emoji, style: const TextStyle(fontSize: 40)),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: const TextStyle(
                            fontSize: 13, color: Colors.white70),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'সেরা স্কোর: $best',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.play_circle_fill, color: color, size: 34),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shared helpers
// ---------------------------------------------------------------------------

Future<void> saveBest(String key, int score) async {
  final prefs = await SharedPreferences.getInstance();
  final current = prefs.getInt(key) ?? 0;
  if (score > current) await prefs.setInt(key, score);
}

class GameOverOverlay extends StatelessWidget {
  const GameOverOverlay({
    super.key,
    required this.score,
    required this.onRestart,
    this.title = 'খেলা শেষ!',
  });

  final int score;
  final VoidCallback onRestart;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.6),
      child: Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 36),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF0B1030),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                title,
                style: const TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF38BDF8),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'তোমার স্কোর: $score',
                style: const TextStyle(fontSize: 17, color: Colors.white70),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: onRestart,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    backgroundColor: const Color(0xFF0284C7),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'আবার খেলো',
                    style: TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('গেম মেনুতে ফিরো',
                    style: TextStyle(color: Colors.white70)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class GameTopBar extends StatelessWidget {
  const GameTopBar({
    super.key,
    required this.title,
    required this.score,
    required this.extra,
  });

  final String title;
  final int score;
  final String extra;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Row(
          children: <Widget>[
            IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back, color: Colors.white),
            ),
            Text(
              title,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const Spacer(),
            Text(
              'স্কোর: $score',
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: Color(0xFFFACC15),
              ),
            ),
            const SizedBox(width: 12),
            Text(extra,
                style:
                    const TextStyle(fontSize: 14, color: Colors.white70)),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Snake
// ---------------------------------------------------------------------------

class SnakeScreen extends StatefulWidget {
  const SnakeScreen({super.key});

  @override
  State<SnakeScreen> createState() => _SnakeScreenState();
}

class _SnakeScreenState extends State<SnakeScreen> {
  static const int cols = 18;
  static const int rows = 26;

  final math.Random _rng = math.Random();
  Timer? _timer;
  List<Point> _snake = <Point>[];
  Point _dir = const Point(1, 0);
  Point _nextDir = const Point(1, 0);
  Point _food = const Point(5, 5);
  int _score = 0;
  bool _over = false;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _reset();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _reset() {
    _timer?.cancel();
    _snake = <Point>[const Point(9, 13), const Point(8, 13), const Point(7, 13)];
    _dir = const Point(1, 0);
    _nextDir = const Point(1, 0);
    _score = 0;
    _over = false;
    _started = false;
    _placeFood();
    _timer = Timer.periodic(const Duration(milliseconds: 170), (_) => _step());
  }

  void _placeFood() {
    while (true) {
      final p = Point(_rng.nextInt(cols), _rng.nextInt(rows));
      if (!_snake.contains(p)) {
        _food = p;
        return;
      }
    }
  }

  void _step() {
    if (_over || !_started) return;
    _dir = _nextDir;
    final head = Point(_snake.first.x + _dir.x, _snake.first.y + _dir.y);
    if (head.x < 0 ||
        head.y < 0 ||
        head.x >= cols ||
        head.y >= rows ||
        _snake.contains(head)) {
      _gameOver();
      return;
    }
    setState(() {
      _snake.insert(0, head);
      if (head == _food) {
        _score += 10;
        SoundFx.instance.play('coin');
        HapticFeedback.selectionClick();
        _placeFood();
        _speedUp();
      } else {
        _snake.removeLast();
      }
    });
  }

  void _speedUp() {
    final ms = math.max(70, 170 - (_score ~/ 50) * 12);
    _timer?.cancel();
    _timer = Timer.periodic(Duration(milliseconds: ms), (_) => _step());
  }

  void _gameOver() {
    _over = true;
    _timer?.cancel();
    SoundFx.instance.play('gameover');
    HapticFeedback.mediumImpact();
    saveBest('best_snake', _score);
    setState(() {});
  }

  void _onSwipe(DragEndDetails d) {
    final v = d.velocity.pixelsPerSecond;
    if (v.distance < 60) return;
    _started = true;
    if (v.dx.abs() > v.dy.abs()) {
      if (_dir.x == 0) _nextDir = Point(v.dx > 0 ? 1 : -1, 0);
    } else {
      if (_dir.y == 0) _nextDir = Point(0, v.dy > 0 ? 1 : -1);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: <Widget>[
          Column(
            children: <Widget>[
              GameTopBar(
                title: 'সাপের খেলা',
                score: _score,
                extra: 'দৈর্ঘ্য: ${_snake.length}',
              ),
              Expanded(
                child: GestureDetector(
                  onPanEnd: _onSwipe,
                  onTap: () => setState(() => _started = true),
                  child: CustomPaint(
                    size: Size.infinite,
                    painter: _SnakePainter(
                      snake: _snake,
                      food: _food,
                      cols: cols,
                      rows: rows,
                    ),
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.all(12),
                child: Text(
                  'সোয়াইপ করে সাপ চালাও — লাল খাবার খেলে স্কোর বাড়বে',
                  style: TextStyle(color: Colors.white60, fontSize: 13),
                ),
              ),
            ],
          ),
          if (!_started && !_over)
            const Center(
              child: Text(
                'শুরু করতে সোয়াইপ করো',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
          if (_over)
            GameOverOverlay(score: _score, onRestart: () => setState(_reset)),
        ],
      ),
    );
  }
}

class Point {
  const Point(this.x, this.y);

  final int x;
  final int y;

  @override
  bool operator ==(Object other) =>
      other is Point && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);
}

class _SnakePainter extends CustomPainter {
  _SnakePainter({
    required this.snake,
    required this.food,
    required this.cols,
    required this.rows,
  });

  final List<Point> snake;
  final Point food;
  final int cols;
  final int rows;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = math.min(size.width / cols, size.height / rows);
    final ox = (size.width - cell * cols) / 2;
    final oy = (size.height - cell * rows) / 2;

    canvas.drawRect(
      Rect.fromLTWH(ox, oy, cell * cols, cell * rows),
      Paint()..color = const Color(0xFF0B1030),
    );
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..strokeWidth = 1;
    for (int i = 0; i <= cols; i++) {
      canvas.drawLine(
          Offset(ox + i * cell, oy), Offset(ox + i * cell, oy + rows * cell), gridPaint);
    }
    for (int i = 0; i <= rows; i++) {
      canvas.drawLine(
          Offset(ox, oy + i * cell), Offset(ox + cols * cell, oy + i * cell), gridPaint);
    }

    canvas.drawCircle(
      Offset(ox + (food.x + 0.5) * cell, oy + (food.y + 0.5) * cell),
      cell * 0.36,
      Paint()..color = const Color(0xFFF87171),
    );

    for (int i = snake.length - 1; i >= 0; i--) {
      final p = snake[i];
      final isHead = i == 0;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
              ox + p.x * cell + 1.5, oy + p.y * cell + 1.5, cell - 3, cell - 3),
          const Radius.circular(5),
        ),
        Paint()
          ..color = isHead
              ? const Color(0xFF4ADE80)
              : const Color(0xFF22C55E).withValues(alpha: 0.75),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SnakePainter oldDelegate) => true;
}

// ---------------------------------------------------------------------------
// Brick Breaker
// ---------------------------------------------------------------------------

class BrickScreen extends StatefulWidget {
  const BrickScreen({super.key});

  @override
  State<BrickScreen> createState() => _BrickScreenState();
}

class _BrickScreenState extends State<BrickScreen>
    with SingleTickerProviderStateMixin {
  static const int brickCols = 7;
  static const int brickRows = 5;

  late final Ticker _ticker;
  Duration _last = Duration.zero;
  Size _size = Size.zero;

  double _paddleX = 0;
  Offset _ball = Offset.zero;
  Offset _vel = const Offset(190, -320);
  List<bool> _bricks = <bool>[];
  int _score = 0;
  int _lives = 3;
  int _level = 1;
  bool _over = false;
  bool _launched = false;

  static const double paddleW = 92;
  static const double paddleH = 14;
  static const double ballR = 9;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick)..start();
    _newLevel();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _newLevel() {
    _bricks = List<bool>.filled(brickCols * brickRows, true);
    _launched = false;
  }

  void _reset() {
    _score = 0;
    _lives = 3;
    _level = 1;
    _over = false;
    _newLevel();
  }

  double get _paddleY => _size.height - 70;

  Rect _brickRect(int i) {
    const margin = 14.0;
    const gap = 6.0;
    final w = (_size.width - margin * 2 - gap * (brickCols - 1)) / brickCols;
    const h = 22.0;
    final col = i % brickCols;
    final row = i ~/ brickCols;
    return Rect.fromLTWH(
      margin + col * (w + gap),
      90 + row * (h + gap),
      w,
      h,
    );
  }

  void _tick(Duration elapsed) {
    final dt = ((elapsed - _last).inMicroseconds / 1e6).clamp(0.0, 0.04);
    _last = elapsed;
    if (_size == Size.zero || _over) return;
    if (!_launched) {
      _ball = Offset(_paddleX, _paddleY - ballR - 2);
      setState(() {});
      return;
    }
    _update(dt);
    setState(() {});
  }

  void _update(double dt) {
    _ball += _vel * dt;

    if (_ball.dx < ballR) {
      _ball = Offset(ballR, _ball.dy);
      _vel = Offset(-_vel.dx, _vel.dy);
    }
    if (_ball.dx > _size.width - ballR) {
      _ball = Offset(_size.width - ballR, _ball.dy);
      _vel = Offset(-_vel.dx, _vel.dy);
    }
    if (_ball.dy < ballR + 50) {
      _ball = Offset(_ball.dx, ballR + 50);
      _vel = Offset(_vel.dx, -_vel.dy);
    }

    // Paddle
    final paddle = Rect.fromCenter(
        center: Offset(_paddleX, _paddleY), width: paddleW, height: paddleH);
    if (_vel.dy > 0 &&
        _ball.dy + ballR >= paddle.top &&
        _ball.dy - ballR <= paddle.bottom &&
        _ball.dx >= paddle.left - ballR &&
        _ball.dx <= paddle.right + ballR) {
      final rel = ((_ball.dx - _paddleX) / (paddleW / 2)).clamp(-1.0, 1.0);
      final speed = _vel.distance;
      final angle = rel * 1.05;
      _vel = Offset(math.sin(angle) * speed, -math.cos(angle) * speed);
      _ball = Offset(_ball.dx, paddle.top - ballR - 1);
    }

    // Bricks
    for (int i = 0; i < _bricks.length; i++) {
      if (!_bricks[i]) continue;
      final r = _brickRect(i);
      if (r.inflate(ballR).contains(_ball)) {
        _bricks[i] = false;
        _score += 10;
        SoundFx.instance.play('pop');
        HapticFeedback.selectionClick();
        final overlapLeft = (_ball.dx + ballR) - r.left;
        final overlapRight = r.right - (_ball.dx - ballR);
        final overlapTop = (_ball.dy + ballR) - r.top;
        final overlapBottom = r.bottom - (_ball.dy - ballR);
        final minH = math.min(overlapLeft, overlapRight);
        final minV = math.min(overlapTop, overlapBottom);
        if (minH < minV) {
          _vel = Offset(-_vel.dx, _vel.dy);
        } else {
          _vel = Offset(_vel.dx, -_vel.dy);
        }
        break;
      }
    }

    if (_bricks.every((b) => !b)) {
      _level += 1;
      SoundFx.instance.play('levelup');
      _vel = _vel * 1.12;
      _newLevel();
      return;
    }

    if (_ball.dy > _size.height + 20) {
      _lives -= 1;
      HapticFeedback.mediumImpact();
      if (_lives <= 0) {
        _over = true;
        SoundFx.instance.play('gameover');
        saveBest('best_brick', _score);
      } else {
        _launched = false;
        _vel = const Offset(190, -320);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          _size = Size(constraints.maxWidth, constraints.maxHeight);
          if (_paddleX == 0) _paddleX = _size.width / 2;
          return Stack(
            children: <Widget>[
              GestureDetector(
                onPanUpdate: (d) {
                  setState(() {
                    _paddleX = (_paddleX + d.delta.dx)
                        .clamp(paddleW / 2, _size.width - paddleW / 2);
                  });
                },
                onTap: () {
                  if (!_launched && !_over) {
                    setState(() => _launched = true);
                  }
                },
                child: CustomPaint(
                  size: Size.infinite,
                  painter: _BrickPainter(
                    size: _size,
                    bricks: _bricks,
                    brickRect: _brickRect,
                    paddleX: _paddleX,
                    paddleY: _paddleY,
                    ball: _ball,
                  ),
                ),
              ),
              GameTopBar(
                title: 'ইট ভাঙা',
                score: _score,
                extra: 'লেভেল: $_level  ❤️$_lives',
              ),
              if (!_launched && !_over)
                const Positioned(
                  left: 0,
                  right: 0,
                  bottom: 130,
                  child: Text(
                    'বল ছাড়তে ট্যাপ করো',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              if (_over)
                GameOverOverlay(
                    score: _score, onRestart: () => setState(_reset)),
            ],
          );
        },
      ),
    );
  }
}

class _BrickPainter extends CustomPainter {
  _BrickPainter({
    required this.size,
    required this.bricks,
    required this.brickRect,
    required this.paddleX,
    required this.paddleY,
    required this.ball,
  });

  final Size size;
  final List<bool> bricks;
  final Rect Function(int) brickRect;
  final double paddleX;
  final double paddleY;
  final Offset ball;

  static const List<Color> rowColors = <Color>[
    Color(0xFFF87171),
    Color(0xFFFB923C),
    Color(0xFFFACC15),
    Color(0xFF4ADE80),
    Color(0xFF38BDF8),
  ];

  @override
  void paint(Canvas canvas, Size canvasSize) {
    canvas.drawRect(
      Offset.zero & canvasSize,
      Paint()..color = const Color(0xFF050816),
    );
    for (int i = 0; i < bricks.length; i++) {
      if (!bricks[i]) continue;
      final row = i ~/ 7;
      canvas.drawRRect(
        RRect.fromRectAndRadius(brickRect(i), const Radius.circular(5)),
        Paint()..color = rowColors[row % rowColors.length],
      );
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: Offset(paddleX, paddleY), width: 92, height: 14),
        const Radius.circular(7),
      ),
      Paint()..color = const Color(0xFF38BDF8),
    );
    canvas.drawCircle(ball, 9, Paint()..color = Colors.white);
    canvas.drawCircle(
      ball,
      13,
      Paint()..color = Colors.white.withValues(alpha: 0.2),
    );
  }

  @override
  bool shouldRepaint(covariant _BrickPainter oldDelegate) => true;
}

// ---------------------------------------------------------------------------
// Star Catch
// ---------------------------------------------------------------------------

class _Falling {
  _Falling(this.pos, this.speed, this.isBomb);

  Offset pos;
  final double speed;
  final bool isBomb;
}

class StarCatchScreen extends StatefulWidget {
  const StarCatchScreen({super.key});

  @override
  State<StarCatchScreen> createState() => _StarCatchScreenState();
}

class _StarCatchScreenState extends State<StarCatchScreen>
    with SingleTickerProviderStateMixin {
  final math.Random _rng = math.Random();
  late final Ticker _ticker;
  Duration _last = Duration.zero;
  Size _size = Size.zero;

  double _basketX = 0;
  final List<_Falling> _items = <_Falling>[];
  double _spawnTimer = 0.3;
  int _score = 0;
  int _lives = 3;
  bool _over = false;
  double _elapsed = 0;

  static const double basketW = 86;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick)..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _reset() {
    _items.clear();
    _score = 0;
    _lives = 3;
    _over = false;
    _elapsed = 0;
    _spawnTimer = 0.3;
  }

  double get _basketY => _size.height - 84;

  void _tick(Duration elapsed) {
    final dt = ((elapsed - _last).inMicroseconds / 1e6).clamp(0.0, 0.04);
    _last = elapsed;
    if (_size == Size.zero || _over) return;
    _elapsed += dt;
    _spawnTimer -= dt;
    if (_spawnTimer <= 0) {
      _spawnTimer = math.max(0.35, 0.85 - _elapsed * 0.008);
      _items.add(_Falling(
        Offset(24 + _rng.nextDouble() * (_size.width - 48), -20),
        170 + _rng.nextDouble() * 140 + _elapsed * 2.2,
        _rng.nextDouble() < 0.22,
      ));
    }
    final caught = <_Falling>[];
    final missed = <_Falling>[];
    for (final it in _items) {
      it.pos = Offset(it.pos.dx, it.pos.dy + it.speed * dt);
      final inBasket = (it.pos.dx - _basketX).abs() < basketW / 2 &&
          (it.pos.dy - _basketY).abs() < 20;
      if (inBasket) {
        caught.add(it);
      } else if (it.pos.dy > _size.height + 16) {
        missed.add(it);
      }
    }
    for (final it in caught) {
      _items.remove(it);
      if (it.isBomb) {
        _lives -= 1;
        SoundFx.instance.play('bomb');
        HapticFeedback.heavyImpact();
      } else {
        _score += 10;
        SoundFx.instance.play('coin');
        HapticFeedback.selectionClick();
      }
    }
    for (final it in missed) {
      _items.remove(it);
      if (!it.isBomb) {
        _lives -= 1;
        HapticFeedback.mediumImpact();
      }
    }
    if (_lives <= 0) {
      _over = true;
      SoundFx.instance.play('gameover');
      saveBest('best_star', _score);
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          _size = Size(constraints.maxWidth, constraints.maxHeight);
          if (_basketX == 0) _basketX = _size.width / 2;
          return Stack(
            children: <Widget>[
              GestureDetector(
                onPanUpdate: (d) {
                  setState(() {
                    _basketX = (_basketX + d.delta.dx)
                        .clamp(basketW / 2, _size.width - basketW / 2);
                  });
                },
                child: CustomPaint(
                  size: Size.infinite,
                  painter: _StarPainter(
                    items: _items,
                    basketX: _basketX,
                    basketY: _basketY,
                  ),
                ),
              ),
              GameTopBar(
                title: 'তারা ধরো',
                score: _score,
                extra: '❤️$_lives',
              ),
              if (_over)
                GameOverOverlay(
                    score: _score, onRestart: () => setState(_reset)),
            ],
          );
        },
      ),
    );
  }
}

class _StarPainter extends CustomPainter {
  _StarPainter({
    required this.items,
    required this.basketX,
    required this.basketY,
  });

  final List<_Falling> items;
  final double basketX;
  final double basketY;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFF0B1030), Color(0xFF050816)],
        ).createShader(Offset.zero & size),
    );
    for (final it in items) {
      if (it.isBomb) {
        canvas.drawCircle(it.pos, 15, Paint()..color = const Color(0xFF374151));
        canvas.drawCircle(
          it.pos + const Offset(5, -13),
          4,
          Paint()..color = const Color(0xFFF97316),
        );
        final tp = TextPainter(
          text: const TextSpan(
            text: '💣',
            style: TextStyle(fontSize: 20),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, it.pos - Offset(tp.width / 2, tp.height / 2));
      } else {
        _drawStar(canvas, it.pos, 15, const Color(0xFFFACC15));
      }
    }
    // Basket
    final basket = Path()
      ..moveTo(basketX - 43, basketY - 12)
      ..lineTo(basketX + 43, basketY - 12)
      ..lineTo(basketX + 32, basketY + 16)
      ..lineTo(basketX - 32, basketY + 16)
      ..close();
    canvas.drawPath(basket, Paint()..color = const Color(0xFFB45309));
    canvas.drawRect(
      Rect.fromLTWH(basketX - 45, basketY - 16, 90, 8),
      Paint()..color = const Color(0xFF92400E),
    );
  }

  void _drawStar(Canvas canvas, Offset center, double r, Color color) {
    final path = Path();
    for (int i = 0; i < 10; i++) {
      final radius = i.isEven ? r : r * 0.45;
      final angle = -math.pi / 2 + i * math.pi / 5;
      final p = Offset(
        center.dx + math.cos(angle) * radius,
        center.dy + math.sin(angle) * radius,
      );
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _StarPainter oldDelegate) => true;
}
