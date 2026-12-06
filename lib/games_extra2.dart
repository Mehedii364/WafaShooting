import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import 'games_extra.dart' show GameOverOverlay, GameTopBar, saveBest;
import 'sound.dart';

// ---------------------------------------------------------------------------
// Flappy Bird
// ---------------------------------------------------------------------------

class _Pipe {
  _Pipe(this.x, this.gapY, this.passed);

  double x;
  final double gapY;
  bool passed;
}

class FlappyScreen extends StatefulWidget {
  const FlappyScreen({super.key});

  @override
  State<FlappyScreen> createState() => _FlappyScreenState();
}

class _FlappyScreenState extends State<FlappyScreen>
    with SingleTickerProviderStateMixin {
  final math.Random _rng = math.Random();
  late final Ticker _ticker;
  Duration _last = Duration.zero;
  Size _size = Size.zero;

  double _birdY = 0;
  double _vel = 0;
  final List<_Pipe> _pipes = <_Pipe>[];
  double _spawn = 0;
  int _score = 0;
  bool _over = false;
  bool _started = false;
  double _wing = 0;

  static const double birdR = 16;
  static const double gap = 168;
  static const double pipeW = 74;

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
    _pipes.clear();
    _score = 0;
    _over = false;
    _started = false;
    _vel = 0;
    _spawn = 1.1;
    _birdY = _size.height / 2;
  }

  double get _birdX => _size.width * 0.3;

  void _tick(Duration elapsed) {
    final dt = ((elapsed - _last).inMicroseconds / 1e6).clamp(0.0, 0.04);
    _last = elapsed;
    if (_size == Size.zero || _over) return;
    _wing += dt * 10;
    if (!_started) {
      _birdY = _size.height / 2 + math.sin(elapsed.inMilliseconds / 300) * 8;
      setState(() {});
      return;
    }
    _vel += 1500 * dt;
    _birdY += _vel * dt;
    _spawn -= dt;
    if (_spawn <= 0) {
      _spawn = 1.55;
      final gapY = 140 + _rng.nextDouble() * (_size.height - 320);
      _pipes.add(_Pipe(_size.width + pipeW, gapY, false));
    }
    final speed = 185 + _score * 4;
    for (final p in _pipes) {
      p.x -= speed * dt;
      if (!p.passed && p.x + pipeW < _birdX - birdR) {
        p.passed = true;
        _score += 1;
        SoundFx.instance.play('coin');
        HapticFeedback.selectionClick();
      }
      final inX = _birdX + birdR > p.x && _birdX - birdR < p.x + pipeW;
      final inGap =
          _birdY - birdR > p.gapY - gap / 2 && _birdY + birdR < p.gapY + gap / 2;
      if (inX && !inGap) _gameOver();
    }
    _pipes.removeWhere((p) => p.x < -pipeW - 10);
    if (_birdY > _size.height - birdR - 40 || _birdY < birdR + 50) {
      _gameOver();
    }
    setState(() {});
  }

  void _gameOver() {
    if (_over) return;
    _over = true;
    SoundFx.instance.play('gameover');
    HapticFeedback.heavyImpact();
    saveBest('best_flappy', _score);
  }

  void _flap() {
    if (_over) return;
    _started = true;
    _vel = -430;
    SoundFx.instance.play('flap');
    HapticFeedback.selectionClick();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          _size = Size(constraints.maxWidth, constraints.maxHeight);
          return Stack(
            children: <Widget>[
              GestureDetector(
                onTap: _flap,
                child: CustomPaint(
                  size: Size.infinite,
                  painter: _FlappyPainter(
                    bird: Offset(_birdX, _birdY),
                    vel: _vel,
                    wing: _wing,
                    pipes: _pipes,
                    gap: gap,
                    pipeW: pipeW,
                  ),
                ),
              ),
              GameTopBar(
                title: 'উড়ন্ত পাখি',
                score: _score,
                extra: '',
              ),
              if (!_started && !_over)
                const Center(
                  child: Text(
                    'ট্যাপ করে পাখি ওড়াও',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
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

class _FlappyPainter extends CustomPainter {
  _FlappyPainter({
    required this.bird,
    required this.vel,
    required this.wing,
    required this.pipes,
    required this.gap,
    required this.pipeW,
  });

  final Offset bird;
  final double vel;
  final double wing;
  final List<_Pipe> pipes;
  final double gap;
  final double pipeW;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFF0EA5E9), Color(0xFF0369A1)],
        ).createShader(Offset.zero & size),
    );
    // clouds
    final cloud = Paint()..color = Colors.white.withValues(alpha: 0.35);
    for (int i = 0; i < 5; i++) {
      final cx = (i * 97.0 + 40) % size.width;
      final cy = 90.0 + (i % 3) * 46;
      canvas.drawCircle(Offset(cx, cy), 20, cloud);
      canvas.drawCircle(Offset(cx + 22, cy + 4), 15, cloud);
      canvas.drawCircle(Offset(cx - 22, cy + 5), 14, cloud);
    }
    // ground
    canvas.drawRect(
      Rect.fromLTWH(0, size.height - 40, size.width, 40),
      Paint()..color = const Color(0xFF16A34A),
    );
    // pipes
    final pipePaint = Paint()..color = const Color(0xFF22C55E);
    final pipeEdge = Paint()..color = const Color(0xFF15803D);
    for (final p in pipes) {
      final topH = p.gapY - gap / 2;
      final botY = p.gapY + gap / 2;
      canvas.drawRect(Rect.fromLTWH(p.x, 0, pipeW, topH), pipePaint);
      canvas.drawRect(Rect.fromLTWH(p.x - 3, topH - 24, pipeW + 6, 24), pipeEdge);
      canvas.drawRect(
          Rect.fromLTWH(p.x, botY, pipeW, size.height - 40 - botY), pipePaint);
      canvas.drawRect(Rect.fromLTWH(p.x - 3, botY, pipeW + 6, 24), pipeEdge);
    }
    // bird
    canvas.save();
    canvas.translate(bird.dx, bird.dy);
    canvas.rotate((vel / 900).clamp(-0.5, 1.1));
    canvas.drawCircle(Offset.zero, 16, Paint()..color = const Color(0xFFFACC15));
    final wingY = math.sin(wing) * 5;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(-4, 3 + wingY), width: 18, height: 10),
      Paint()..color = const Color(0xFFF97316),
    );
    canvas.drawCircle(
        const Offset(6, -4), 4.5, Paint()..color = Colors.white);
    canvas.drawCircle(
        const Offset(7.5, -4), 2.2, Paint()..color = Colors.black);
    final beak = Path()
      ..moveTo(13, 1)
      ..lineTo(24, 4)
      ..lineTo(13, 8)
      ..close();
    canvas.drawPath(beak, Paint()..color = const Color(0xFFEA580C));
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _FlappyPainter oldDelegate) => true;
}

// ---------------------------------------------------------------------------
// Memory Match
// ---------------------------------------------------------------------------

class MemoryScreen extends StatefulWidget {
  const MemoryScreen({super.key});

  @override
  State<MemoryScreen> createState() => _MemoryScreenState();
}

class _MemoryScreenState extends State<MemoryScreen> {
  static const List<String> emojis = <String>[
    '🍎', '🚗', '🐶', '⚽', '🎸', '🌙', '🍓', '🚀',
  ];

  List<int> _cards = <int>[];
  final Set<int> _flipped = <int>{};
  final Set<int> _matched = <int>{};
  int? _first;
  bool _lock = false;
  int _moves = 0;
  int _seconds = 0;
  Timer? _timer;
  bool _won = false;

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
    _cards = <int>[0, 1, 2, 3, 4, 5, 6, 7, 0, 1, 2, 3, 4, 5, 6, 7]
      ..shuffle(math.Random());
    _flipped.clear();
    _matched.clear();
    _first = null;
    _lock = false;
    _moves = 0;
    _seconds = 0;
    _won = false;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!_won) setState(() => _seconds += 1);
    });
  }

  int get _score {
    if (!_won) return _matched.length * 50;
    final base = 1000 - _moves * 12 - _seconds * 3;
    return math.max(100, base);
  }

  void _tap(int i) {
    if (_lock || _flipped.contains(i) || _matched.contains(i) || _won) return;
    setState(() => _flipped.add(i));
    HapticFeedback.selectionClick();
    if (_first == null) {
      _first = i;
      return;
    }
    _moves += 1;
    if (_cards[_first!] == _cards[i]) {
      _matched.addAll(<int>[_first!, i]);
      _flipped.removeAll(<int>[_first!, i]);
      _first = null;
      SoundFx.instance.play('coin');
      HapticFeedback.mediumImpact();
      if (_matched.length == 16) {
        _won = true;
        SoundFx.instance.play('win');
        saveBest('best_memory', _score);
      }
      setState(() {});
    } else {
      _lock = true;
      final a = _first!;
      _first = null;
      Timer(const Duration(milliseconds: 650), () {
        if (!mounted) return;
        setState(() {
          _flipped.removeAll(<int>[a, i]);
          _lock = false;
        });
      });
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
                title: 'মেমোরি ম্যাচ',
                score: _score,
                extra: 'চাল: $_moves  ⏱$_secondsসে',
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'একই রকম দুটো কার্ড মেলাও — কম চালে শেষ করলে বেশি স্কোর',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white60, fontSize: 13),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: GridView.builder(
                    itemCount: 16,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                    ),
                    itemBuilder: (context, i) {
                      final open =
                          _flipped.contains(i) || _matched.contains(i);
                      return GestureDetector(
                        onTap: () => _tap(i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            color: _matched.contains(i)
                                ? const Color(0xFF14532D)
                                : open
                                    ? const Color(0xFF1E3A8A)
                                    : const Color(0xFF7C3AED),
                            border: Border.all(
                              color: _matched.contains(i)
                                  ? const Color(0xFF4ADE80)
                                  : Colors.white.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Center(
                            child: Text(
                              open ? emojis[_cards[i]] : '❓',
                              style: const TextStyle(fontSize: 34),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
          if (_won)
            GameOverOverlay(
              score: _score,
              title: '🎉 জিতেছ!',
              onRestart: () => setState(_reset),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Aim Trainer
// ---------------------------------------------------------------------------

class AimScreen extends StatefulWidget {
  const AimScreen({super.key});

  @override
  State<AimScreen> createState() => _AimScreenState();
}

class _AimScreenState extends State<AimScreen>
    with SingleTickerProviderStateMixin {
  final math.Random _rng = math.Random();
  late final Ticker _ticker;
  Duration _last = Duration.zero;
  Size _size = Size.zero;

  Offset _target = const Offset(100, 200);
  double _radius = 34;
  double _timeLeft = 30;
  int _hits = 0;
  int _misses = 0;
  bool _over = false;
  bool _started = false;
  final List<Offset> _ripples = <Offset>[];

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
    _hits = 0;
    _misses = 0;
    _timeLeft = 30;
    _over = false;
    _started = false;
    _radius = 34;
    _newTarget();
  }

  void _newTarget() {
    if (_size == Size.zero) return;
    _target = Offset(
      50 + _rng.nextDouble() * (_size.width - 100),
      130 + _rng.nextDouble() * (_size.height - 240),
    );
    _radius = math.max(18, 34 - _hits * 0.7);
  }

  void _tick(Duration elapsed) {
    final dt = ((elapsed - _last).inMicroseconds / 1e6).clamp(0.0, 0.04);
    _last = elapsed;
    if (_size == Size.zero || _over || !_started) return;
    _timeLeft -= dt;
    if (_timeLeft <= 0) {
      _timeLeft = 0;
      _over = true;
      SoundFx.instance.play('gameover');
      saveBest('best_aim', _hits * 10 - _misses * 2);
      HapticFeedback.heavyImpact();
    }
    setState(() {});
  }

  void _tap(TapDownDetails d) {
    if (_over) return;
    if (!_started) {
      _started = true;
      _newTarget();
      setState(() {});
      return;
    }
    final pos = d.localPosition;
    if ((pos - _target).distance <= _radius + 6) {
      _hits += 1;
      SoundFx.instance.play('pop');
      _ripples.add(pos);
      HapticFeedback.selectionClick();
      _newTarget();
    } else {
      _misses += 1;
      SoundFx.instance.play('hit');
      _timeLeft = math.max(0, _timeLeft - 0.5);
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final score = _hits * 10 - _misses * 2;
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          _size = Size(constraints.maxWidth, constraints.maxHeight);
          return Stack(
            children: <Widget>[
              GestureDetector(
                onTapDown: _tap,
                child: CustomPaint(
                  size: Size.infinite,
                  painter: _AimPainter(
                    target: _target,
                    radius: _radius,
                    started: _started,
                    timeLeft: _timeLeft,
                  ),
                ),
              ),
              GameTopBar(
                title: 'নিশানা',
                score: score,
                extra: 'হিট: $_hits  মিস: $_misses',
              ),
              if (!_started && !_over)
                const Center(
                  child: Text(
                    'শুরু করতে ট্যাপ করো — ৩০ সেকেন্ডে যত বেশি টার্গেট মারো!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              if (_over)
                GameOverOverlay(
                    score: score, onRestart: () => setState(_reset)),
            ],
          );
        },
      ),
    );
  }
}

class _AimPainter extends CustomPainter {
  _AimPainter({
    required this.target,
    required this.radius,
    required this.started,
    required this.timeLeft,
  });

  final Offset target;
  final double radius;
  final bool started;
  final double timeLeft;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFF111827), Color(0xFF050816)],
        ).createShader(Offset.zero & size),
    );
    // time bar
    canvas.drawRect(
      Rect.fromLTWH(16, 74, size.width - 32, 8),
      Paint()..color = Colors.white.withValues(alpha: 0.15),
    );
    canvas.drawRect(
      Rect.fromLTWH(16, 74, (size.width - 32) * (timeLeft / 30), 8),
      Paint()..color = timeLeft < 8 ? Colors.redAccent : const Color(0xFF4ADE80),
    );
    if (!started) return;
    canvas.drawCircle(target, radius, Paint()..color = Colors.white);
    canvas.drawCircle(
        target, radius * 0.72, Paint()..color = const Color(0xFFEF4444));
    canvas.drawCircle(target, radius * 0.44, Paint()..color = Colors.white);
    canvas.drawCircle(
        target, radius * 0.2, Paint()..color = const Color(0xFFEF4444));
  }

  @override
  bool shouldRepaint(covariant _AimPainter oldDelegate) => true;
}

// ---------------------------------------------------------------------------
// Car Racing (dodge)
// ---------------------------------------------------------------------------

class _Traffic {
  _Traffic(this.lane, this.y, this.color, this.speed);

  int lane;
  double y;
  final Color color;
  final double speed;
}

class RacingScreen extends StatefulWidget {
  const RacingScreen({super.key});

  @override
  State<RacingScreen> createState() => _RacingScreenState();
}

class _RacingScreenState extends State<RacingScreen>
    with SingleTickerProviderStateMixin {
  final math.Random _rng = math.Random();
  late final Ticker _ticker;
  Duration _last = Duration.zero;
  Size _size = Size.zero;

  int _lane = 1;
  double _carX = 0;
  final List<_Traffic> _cars = <_Traffic>[];
  double _spawn = 0.4;
  double _distance = 0;
  double _roadOffset = 0;
  bool _over = false;

  static const List<Color> trafficColors = <Color>[
    Color(0xFFF87171),
    Color(0xFFFACC15),
    Color(0xFF38BDF8),
    Color(0xFFA78BFA),
    Color(0xFF4ADE80),
  ];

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
    _cars.clear();
    _lane = 1;
    _distance = 0;
    _spawn = 0.4;
    _over = false;
  }

  double _laneX(int lane) {
    final roadW = _size.width * 0.82;
    final left = (_size.width - roadW) / 2;
    return left + roadW * (lane + 0.5) / 3;
  }

  double get _carY => _size.height - 110;

  void _tick(Duration elapsed) {
    final dt = ((elapsed - _last).inMicroseconds / 1e6).clamp(0.0, 0.04);
    _last = elapsed;
    if (_size == Size.zero || _over) return;
    final speed = 320 + _distance * 0.35;
    _distance += dt * speed / 10;
    _roadOffset = (_roadOffset + speed * dt) % 64;
    _carX += (_laneX(_lane) - _carX) * math.min(1, dt * 14);
    _spawn -= dt;
    if (_spawn <= 0) {
      _spawn = math.max(0.45, 0.95 - _distance * 0.0012);
      _cars.add(_Traffic(
        _rng.nextInt(3),
        -70,
        trafficColors[_rng.nextInt(trafficColors.length)],
        speed * (0.55 + _rng.nextDouble() * 0.25),
      ));
    }
    for (final c in _cars) {
      c.y += (speed - c.speed * 0.35) * dt;
      final dx = (_laneX(c.lane) - _carX).abs();
      final dy = (c.y - _carY).abs();
      if (dx < 46 && dy < 78) {
        _over = true;
        SoundFx.instance.play('crash');
        HapticFeedback.heavyImpact();
        saveBest('best_racing', _distance.toInt());
      }
    }
    _cars.removeWhere((c) => c.y > _size.height + 80);
    setState(() {});
  }

  void _move(int dir) {
    if (_over) return;
    setState(() => _lane = (_lane + dir).clamp(0, 2));
    HapticFeedback.selectionClick();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          _size = Size(constraints.maxWidth, constraints.maxHeight);
          if (_carX == 0) _carX = _laneX(1);
          return Stack(
            children: <Widget>[
              GestureDetector(
                onHorizontalDragEnd: (d) {
                  final v = d.velocity.pixelsPerSecond.dx;
                  if (v.abs() > 80) _move(v > 0 ? 1 : -1);
                },
                onTapDown: (d) {
                  _move(d.localPosition.dx < _size.width / 2 ? -1 : 1);
                },
                child: CustomPaint(
                  size: Size.infinite,
                  painter: _RacingPainter(
                    carX: _carX,
                    carY: _carY,
                    cars: _cars,
                    laneX: _laneX,
                    roadOffset: _roadOffset,
                  ),
                ),
              ),
              GameTopBar(
                title: 'রেসিং',
                score: _distance.toInt(),
                extra: 'গতি: ${(60 + _distance * 0.06).toInt()} km/h',
              ),
              const Positioned(
                left: 0,
                right: 0,
                bottom: 14,
                child: Text(
                  'বামে/ডানে ট্যাপ বা সোয়াইপ করে লেন বদলাও',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white60, fontSize: 13),
                ),
              ),
              if (_over)
                GameOverOverlay(
                    score: _distance.toInt(),
                    onRestart: () => setState(_reset)),
            ],
          );
        },
      ),
    );
  }
}

class _RacingPainter extends CustomPainter {
  _RacingPainter({
    required this.carX,
    required this.carY,
    required this.cars,
    required this.laneX,
    required this.roadOffset,
  });

  final double carX;
  final double carY;
  final List<_Traffic> cars;
  final double Function(int) laneX;
  final double roadOffset;

  void _drawCar(Canvas canvas, double x, double y, Color color) {
    final body = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(x, y), width: 52, height: 86),
      const Radius.circular(12),
    );
    canvas.drawRRect(body, Paint()..color = color);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(x, y - 6), width: 40, height: 34),
        const Radius.circular(8),
      ),
      Paint()..color = const Color(0xFF0F172A).withValues(alpha: 0.75),
    );
    canvas.drawCircle(
        Offset(x - 18, y - 38), 5, Paint()..color = const Color(0xFFFEF08A));
    canvas.drawCircle(
        Offset(x + 18, y - 38), 5, Paint()..color = const Color(0xFFFEF08A));
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF14532D),
    );
    final roadW = size.width * 0.82;
    final left = (size.width - roadW) / 2;
    canvas.drawRect(
      Rect.fromLTWH(left, 0, roadW, size.height),
      Paint()..color = const Color(0xFF1F2937),
    );
    final dash = Paint()..color = Colors.white.withValues(alpha: 0.7);
    for (int lane = 1; lane <= 2; lane++) {
      final x = left + roadW * lane / 3;
      for (double y = -64 + roadOffset; y < size.height; y += 64) {
        canvas.drawRect(Rect.fromLTWH(x - 3, y, 6, 34), dash);
      }
    }
    for (final c in cars) {
      _drawCar(canvas, laneX(c.lane), c.y, c.color);
    }
    _drawCar(canvas, carX, carY, const Color(0xFF0284C7));
  }

  @override
  bool shouldRepaint(covariant _RacingPainter oldDelegate) => true;
}

// ---------------------------------------------------------------------------
// 2048
// ---------------------------------------------------------------------------

class Game2048Screen extends StatefulWidget {
  const Game2048Screen({super.key});

  @override
  State<Game2048Screen> createState() => _Game2048ScreenState();
}

class _Game2048ScreenState extends State<Game2048Screen> {
  final math.Random _rng = math.Random();
  List<int> _grid = List<int>.filled(16, 0);
  int _score = 0;
  bool _over = false;
  bool _won = false;

  @override
  void initState() {
    super.initState();
    _reset();
  }

  void _reset() {
    _grid = List<int>.filled(16, 0);
    _score = 0;
    _over = false;
    _won = false;
    _spawn();
    _spawn();
  }

  void _spawn() {
    final empty = <int>[
      for (int i = 0; i < 16; i++)
        if (_grid[i] == 0) i,
    ];
    if (empty.isEmpty) return;
    _grid[empty[_rng.nextInt(empty.length)]] = _rng.nextDouble() < 0.9 ? 2 : 4;
  }

  List<int> _slide(List<int> line) {
    final vals = line.where((v) => v != 0).toList();
    final out = <int>[];
    int i = 0;
    while (i < vals.length) {
      if (i + 1 < vals.length && vals[i] == vals[i + 1]) {
        out.add(vals[i] * 2);
        _score += vals[i] * 2;
        SoundFx.instance.play('merge');
        if (vals[i] * 2 == 2048) _won = true;
        i += 2;
      } else {
        out.add(vals[i]);
        i += 1;
      }
    }
    while (out.length < 4) {
      out.add(0);
    }
    return out;
  }

  void _move(int dx, int dy) {
    if (_over) return;
    final old = List<int>.from(_grid);
    final next = List<int>.filled(16, 0);
    for (int a = 0; a < 4; a++) {
      final line = <int>[];
      for (int b = 0; b < 4; b++) {
        final x = dx == 1 ? 3 - b : (dx == -1 ? b : a);
        final y = dy == 1 ? 3 - b : (dy == -1 ? b : a);
        line.add(_grid[y * 4 + x]);
      }
      final slid = _slide(line);
      for (int b = 0; b < 4; b++) {
        final x = dx == 1 ? 3 - b : (dx == -1 ? b : a);
        final y = dy == 1 ? 3 - b : (dy == -1 ? b : a);
        next[y * 4 + x] = slid[b];
      }
    }
    bool changed = false;
    for (int i = 0; i < 16; i++) {
      if (next[i] != old[i]) changed = true;
    }
    if (!changed) return;
    _grid = next;
    _spawn();
    HapticFeedback.selectionClick();
    if (!_canMove()) {
      _over = true;
      SoundFx.instance.play('gameover');
      saveBest('best_2048', _score);
    }
    setState(() {});
  }

  bool _canMove() {
    for (int i = 0; i < 16; i++) {
      if (_grid[i] == 0) return true;
      final x = i % 4;
      final y = i ~/ 4;
      if (x < 3 && _grid[i] == _grid[i + 1]) return true;
      if (y < 3 && _grid[i] == _grid[i + 4]) return true;
    }
    return false;
  }

  Color _tileColor(int v) {
    switch (v) {
      case 2:
        return const Color(0xFF334155);
      case 4:
        return const Color(0xFF475569);
      case 8:
        return const Color(0xFFF59E0B);
      case 16:
        return const Color(0xFFF97316);
      case 32:
        return const Color(0xFFEF4444);
      case 64:
        return const Color(0xFFDC2626);
      case 128:
        return const Color(0xFFEAB308);
      case 256:
        return const Color(0xFFCA8A04);
      case 512:
        return const Color(0xFF22C55E);
      case 1024:
        return const Color(0xFF0EA5E9);
      case 2048:
        return const Color(0xFF7C3AED);
      default:
        return const Color(0xFF1E293B);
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
                title: '২০৪৮',
                score: _score,
                extra: _won ? '🎉 ২০৪৮ হয়েছে!' : '',
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'সোয়াইপ করে টাইল সরাও — একই সংখ্যা মিললে দ্বিগুণ হবে',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white60, fontSize: 13),
                ),
              ),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: GestureDetector(
                  onPanEnd: (d) {
                    final v = d.velocity.pixelsPerSecond;
                    if (v.distance < 60) return;
                    if (v.dx.abs() > v.dy.abs()) {
                      _move(v.dx > 0 ? 1 : -1, 0);
                    } else {
                      _move(0, v.dy > 0 ? 1 : -1);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F172A),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.12)),
                    ),
                    child: GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: 16,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                      ),
                      itemBuilder: (context, i) {
                        final v = _grid[i];
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 140),
                          decoration: BoxDecoration(
                            color: _tileColor(v),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              v == 0 ? '' : '$v',
                              style: TextStyle(
                                fontSize: v >= 1024 ? 20 : 26,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => setState(_reset),
                child: const Text('নতুন খেলা',
                    style: TextStyle(color: Color(0xFF38BDF8))),
              ),
            ],
          ),
          if (_over)
            GameOverOverlay(
                score: _score, onRestart: () => setState(_reset)),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Tic Tac Toe vs AI
// ---------------------------------------------------------------------------

class TicTacToeScreen extends StatefulWidget {
  const TicTacToeScreen({super.key});

  @override
  State<TicTacToeScreen> createState() => _TicTacToeScreenState();
}

class _TicTacToeScreenState extends State<TicTacToeScreen> {
  final math.Random _rng = math.Random();
  List<String> _board = List<String>.filled(9, '');
  String _result = '';
  int _wins = 0;
  int _losses = 0;
  int _draws = 0;
  bool _aiThinking = false;

  static const List<List<int>> lines = <List<int>>[
    <int>[0, 1, 2], <int>[3, 4, 5], <int>[6, 7, 8],
    <int>[0, 3, 6], <int>[1, 4, 7], <int>[2, 5, 8],
    <int>[0, 4, 8], <int>[2, 4, 6],
  ];

  void _reset() {
    _board = List<String>.filled(9, '');
    _result = '';
    _aiThinking = false;
  }

  String? _winner(List<String> b) {
    for (final l in lines) {
      if (b[l[0]].isNotEmpty && b[l[0]] == b[l[1]] && b[l[1]] == b[l[2]]) {
        return b[l[0]];
      }
    }
    return null;
  }

  int _minimax(List<String> b, bool aiTurn) {
    final w = _winner(b);
    if (w == 'O') return 10;
    if (w == 'X') return -10;
    if (!b.contains('')) return 0;
    int best = aiTurn ? -100 : 100;
    for (int i = 0; i < 9; i++) {
      if (b[i] != '') continue;
      b[i] = aiTurn ? 'O' : 'X';
      final s = _minimax(b, !aiTurn);
      b[i] = '';
      best = aiTurn ? math.max(best, s) : math.min(best, s);
    }
    return best;
  }

  int _aiMove() {
    // 25% random for fun, else perfect minimax.
    final empty = <int>[for (int i = 0; i < 9; i++) if (_board[i] == '') i];
    if (_rng.nextDouble() < 0.25) return empty[_rng.nextInt(empty.length)];
    int bestScore = -100;
    int bestMove = empty.first;
    for (final i in empty) {
      _board[i] = 'O';
      final s = _minimax(_board, false);
      _board[i] = '';
      if (s > bestScore) {
        bestScore = s;
        bestMove = i;
      }
    }
    return bestMove;
  }

  void _checkEnd() {
    final w = _winner(_board);
    if (w == 'X') {
      _result = '🎉 তুমি জিতেছ!';
      SoundFx.instance.play('win');
      _wins += 1;
      saveBest('best_ttt', _wins);
    } else if (w == 'O') {
      _result = '🤖 AI জিতেছে';
      SoundFx.instance.play('gameover');
      _losses += 1;
    } else if (!_board.contains('')) {
      _result = '🤝 ড্র হয়েছে';
      _draws += 1;
    }
  }

  void _tap(int i) {
    if (_board[i] != '' || _result.isNotEmpty || _aiThinking) return;
    setState(() => _board[i] = 'X');
    SoundFx.instance.play('pop');
    HapticFeedback.selectionClick();
    _checkEnd();
    if (_result.isNotEmpty) {
      setState(() {});
      return;
    }
    _aiThinking = true;
    Timer(const Duration(milliseconds: 380), () {
      if (!mounted) return;
      setState(() {
        _board[_aiMove()] = 'O';
        _aiThinking = false;
        _checkEnd();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: <Widget>[
          GameTopBar(
            title: 'টিক ট্যাক টো',
            score: _wins,
            extra: 'জয় $_wins • হার $_losses • ড্র $_draws',
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'তুমি ❌, AI ⭕ — টানা তিনটা মেলাও',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white60, fontSize: 14),
            ),
          ),
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 26),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 9,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
              ),
              itemBuilder: (context, i) {
                final v = _board[i];
                return GestureDetector(
                  onTap: () => _tap(i),
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F172A),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.14)),
                    ),
                    child: Center(
                      child: Text(
                        v == 'X' ? '❌' : (v == 'O' ? '⭕' : ''),
                        style: const TextStyle(fontSize: 44),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 22),
          if (_result.isNotEmpty) ...<Widget>[
            Text(
              _result,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: Color(0xFFFACC15),
              ),
            ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: () => setState(_reset),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF0284C7),
                padding:
                    const EdgeInsets.symmetric(horizontal: 28, vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text('আবার খেলো',
                  style:
                      TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            ),
          ],
        ],
      ),
    );
  }
}
