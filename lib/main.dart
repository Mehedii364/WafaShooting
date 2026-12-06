import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'games_extra.dart';
import 'sound.dart';
import 'sound.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SoundFx.instance.init();
  SystemChrome.setPreferredOrientations(<DeviceOrientation>[
    DeviceOrientation.portraitUp,
  ]);
  runApp(const WafaShootingApp());
}

class WafaShootingApp extends StatelessWidget {
  const WafaShootingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WAFA Games',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF050816),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF38BDF8),
          secondary: Color(0xFFFACC15),
        ),
        useMaterial3: true,
      ),
      home: const GamesHub(),
    );
  }
}

// ---------------------------------------------------------------------------
// Menu
// ---------------------------------------------------------------------------

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  int _best = 0;

  @override
  void initState() {
    super.initState();
    _loadBest();
  }

  Future<void> _loadBest() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() => _best = prefs.getInt('best_score') ?? 0);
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
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const SizedBox(
                    width: 120,
                    height: 120,
                    child: CustomPaint(painter: _HeroShipPainter()),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'WAFA SHOOTING',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                      color: Color(0xFF38BDF8),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'মহাকাশ যুদ্ধ — শত্রু জাহাজ ধ্বংস করো!',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 15, color: Colors.white70),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.12)),
                    ),
                    child: Text(
                      'সেরা স্কোর: $_best',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFFACC15),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const GameScreen(),
                          ),
                        );
                        _loadBest();
                      },
                      icon: const Icon(Icons.rocket_launch, size: 26),
                      label: const Text(
                        'খেলা শুরু করো',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w800),
                      ),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: const Color(0xFF0284C7),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  const _HowToRow(
                    icon: Icons.touch_app,
                    text: 'আঙুল টেনে জাহাজ চালাও — গুলি নিজে নিজেই চলবে',
                  ),
                  const _HowToRow(
                    icon: Icons.bolt,
                    text: 'W পেলে অস্ত্র শক্তিশালী, S পেলে ঢাল, + পেলে বাড়তি জীবন',
                  ),
                  const _HowToRow(
                    icon: Icons.trending_up,
                    text: 'লেভেল বাড়লে শত্রু দ্রুত ও বেশি হবে — সাবধান!',
                  ),
                  const SizedBox(height: 26),
                  const Text(
                    'Mehedi364 • WAFA ZONE',
                    style: TextStyle(fontSize: 13, color: Colors.white54),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HowToRow extends StatelessWidget {
  const _HowToRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 20, color: const Color(0xFF38BDF8)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 14, color: Colors.white70),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroShipPainter extends CustomPainter {
  const _HeroShipPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final glow = Paint()
      ..color = const Color(0xFF38BDF8).withValues(alpha: 0.25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18);
    canvas.drawCircle(Offset(cx, cy), 34, glow);
    drawPlayerShip(canvas, Offset(cx, cy), 46, 0);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ---------------------------------------------------------------------------
// Drawing helpers (shared by menu + game)
// ---------------------------------------------------------------------------

void drawPlayerShip(Canvas canvas, Offset center, double r, double tilt) {
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.rotate(tilt);

  // Flame
  final flame = Path()
    ..moveTo(-r * 0.22, r * 0.55)
    ..lineTo(0, r * 1.25)
    ..lineTo(r * 0.22, r * 0.55)
    ..close();
  canvas.drawPath(
    flame,
    Paint()..color = const Color(0xFFF97316).withValues(alpha: 0.85),
  );

  // Wings
  final wingPaint = Paint()..color = const Color(0xFF0369A1);
  final leftWing = Path()
    ..moveTo(-r * 0.25, r * 0.1)
    ..lineTo(-r * 1.05, r * 0.75)
    ..lineTo(-r * 0.3, r * 0.65)
    ..close();
  final rightWing = Path()
    ..moveTo(r * 0.25, r * 0.1)
    ..lineTo(r * 1.05, r * 0.75)
    ..lineTo(r * 0.3, r * 0.65)
    ..close();
  canvas.drawPath(leftWing, wingPaint);
  canvas.drawPath(rightWing, wingPaint);

  // Body
  final body = Path()
    ..moveTo(0, -r)
    ..quadraticBezierTo(r * 0.45, -r * 0.1, r * 0.32, r * 0.6)
    ..lineTo(-r * 0.32, r * 0.6)
    ..quadraticBezierTo(-r * 0.45, -r * 0.1, 0, -r)
    ..close();
  canvas.drawPath(body, Paint()..color = const Color(0xFF38BDF8));
  canvas.drawPath(
    body,
    Paint()
      ..color = const Color(0xFFBAE6FD)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6,
  );

  // Cockpit
  canvas.drawCircle(
    Offset(0, -r * 0.18),
    r * 0.2,
    Paint()..color = const Color(0xFFFACC15),
  );
  canvas.restore();
}

// ---------------------------------------------------------------------------
// Game entities
// ---------------------------------------------------------------------------

enum EnemyKind { normal, zigzag, tank, kamikaze }

enum PowerKind { weapon, shield, life }

class Bullet {
  Bullet(this.pos, this.vel, {required this.friendly});

  Offset pos;
  Offset vel;
  final bool friendly;
}

class Enemy {
  Enemy({
    required this.pos,
    required this.kind,
    required this.hp,
    required this.maxHp,
    required this.speed,
    required this.phase,
  });

  Offset pos;
  final EnemyKind kind;
  int hp;
  final int maxHp;
  final double speed;
  final double phase;
  double shootTimer = 1.2;
  double age = 0;

  double get radius => kind == EnemyKind.tank ? 26 : 16;

  int get scoreValue => switch (kind) {
        EnemyKind.normal => 10,
        EnemyKind.zigzag => 20,
        EnemyKind.kamikaze => 30,
        EnemyKind.tank => 60,
      };
}

class Particle {
  Particle(this.pos, this.vel, this.life, this.color, this.size);

  Offset pos;
  Offset vel;
  double life;
  final Color color;
  final double size;
}

class PowerUp {
  PowerUp(this.pos, this.kind);

  Offset pos;
  final PowerKind kind;
}

class StarDot {
  StarDot(this.pos, this.speed, this.size);

  Offset pos;
  final double speed;
  final double size;
}

// ---------------------------------------------------------------------------
// Game screen
// ---------------------------------------------------------------------------

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  final math.Random _rng = math.Random();
  late final Ticker _ticker;
  Duration _lastTick = Duration.zero;

  Size _size = Size.zero;

  Offset _player = Offset.zero;
  double _tilt = 0;
  double _fireTimer = 0;
  int _weapon = 1;
  double _shieldTimer = 0;
  double _invulnTimer = 0;

  final List<Bullet> _bullets = <Bullet>[];
  final List<Enemy> _enemies = <Enemy>[];
  final List<Particle> _particles = <Particle>[];
  final List<PowerUp> _powerUps = <PowerUp>[];
  final List<StarDot> _stars = <StarDot>[];

  double _spawnTimer = 0.4;
  int _score = 0;
  int _best = 0;
  int _lives = 3;
  int _kills = 0;
  bool _paused = false;
  bool _gameOver = false;
  bool _started = false;

  int get _level => 1 + (_kills ~/ 15);

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick)..start();
    _loadBest();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  Future<void> _loadBest() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() => _best = prefs.getInt('best_score') ?? 0);
  }

  Future<void> _saveBest() async {
    if (_score <= _best) return;
    _best = _score;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('best_score', _best);
  }

  void _reset() {
    _bullets.clear();
    _enemies.clear();
    _particles.clear();
    _powerUps.clear();
    _score = 0;
    _lives = 3;
    _kills = 0;
    _weapon = 1;
    _shieldTimer = 0;
    _invulnTimer = 0;
    _spawnTimer = 0.4;
    _fireTimer = 0;
    _gameOver = false;
    _paused = false;
    _player = Offset(_size.width / 2, _size.height * 0.8);
  }

  void _onTick(Duration elapsed) {
    final dtRaw = (elapsed - _lastTick).inMicroseconds / 1e6;
    _lastTick = elapsed;
    if (_size == Size.zero) return;
    if (!_started) {
      _started = true;
      _player = Offset(_size.width / 2, _size.height * 0.8);
      for (int i = 0; i < 90; i++) {
        _stars.add(StarDot(
          Offset(_rng.nextDouble() * _size.width,
              _rng.nextDouble() * _size.height),
          30 + _rng.nextDouble() * 120,
          0.8 + _rng.nextDouble() * 1.8,
        ));
      }
    }
    if (_paused || _gameOver) {
      setState(() {});
      return;
    }
    final dt = dtRaw.clamp(0.0, 0.05);
    _update(dt);
    setState(() {});
  }

  void _update(double dt) {
    // Stars
    for (final s in _stars) {
      s.pos = Offset(s.pos.dx, s.pos.dy + s.speed * dt);
      if (s.pos.dy > _size.height + 4) {
        s.pos = Offset(_rng.nextDouble() * _size.width, -4);
      }
    }

    _tilt *= 0.86;
    if (_shieldTimer > 0) _shieldTimer -= dt;
    if (_invulnTimer > 0) _invulnTimer -= dt;

    // Player fire
    _fireTimer -= dt;
    if (_fireTimer <= 0) {
      _fireTimer = 0.17;
      _firePlayer();
    }

    // Spawn enemies
    _spawnTimer -= dt;
    if (_spawnTimer <= 0) {
      final base = (1.05 - _level * 0.07).clamp(0.32, 1.05);
      _spawnTimer = base * (0.7 + _rng.nextDouble() * 0.6);
      _spawnEnemy();
    }

    // Bullets
    for (final b in _bullets) {
      b.pos += b.vel * dt;
    }
    _bullets.removeWhere((b) =>
        b.pos.dy < -30 ||
        b.pos.dy > _size.height + 30 ||
        b.pos.dx < -30 ||
        b.pos.dx > _size.width + 30);

    // Enemies
    for (final e in _enemies) {
      e.age += dt;
      switch (e.kind) {
        case EnemyKind.normal:
          e.pos = Offset(e.pos.dx, e.pos.dy + e.speed * dt);
        case EnemyKind.zigzag:
          e.pos = Offset(
            e.pos.dx + math.sin(e.age * 3.2 + e.phase) * 130 * dt,
            e.pos.dy + e.speed * dt,
          );
        case EnemyKind.tank:
          e.pos = Offset(e.pos.dx, e.pos.dy + e.speed * dt);
          e.shootTimer -= dt;
          if (e.shootTimer <= 0 && e.pos.dy > 10) {
            e.shootTimer = 1.5 + _rng.nextDouble();
            _enemyShoot(e);
          }
        case EnemyKind.kamikaze:
          final dir = (_player - e.pos);
          final dist = dir.distance == 0 ? 1.0 : dir.distance;
          e.pos += (dir / dist) * e.speed * dt;
      }
      if (_level >= 3 && e.kind == EnemyKind.normal) {
        e.shootTimer -= dt;
        if (e.shootTimer <= 0 && e.pos.dy > 10 && _rng.nextDouble() < 0.5) {
          e.shootTimer = 2.4 + _rng.nextDouble() * 1.5;
          _enemyShoot(e);
        }
      }
    }
    _enemies.removeWhere((e) => e.pos.dy > _size.height + 50);

    // Power-ups fall
    for (final p in _powerUps) {
      p.pos = Offset(p.pos.dx, p.pos.dy + 150 * dt);
    }
    _powerUps.removeWhere((p) => p.pos.dy > _size.height + 30);

    // Particles
    for (final p in _particles) {
      p.pos += p.vel * dt;
      p.vel *= 0.92;
      p.life -= dt;
    }
    _particles.removeWhere((p) => p.life <= 0);

    _collide();
  }

  void _firePlayer() {
    SoundFx.instance.play('shoot');
    const speed = 620.0;
    switch (_weapon) {
      case 1:
        _bullets.add(Bullet(
            _player + const Offset(0, -22), const Offset(0, -speed),
            friendly: true));
      case 2:
        _bullets.add(Bullet(
            _player + const Offset(-9, -14), const Offset(0, -speed),
            friendly: true));
        _bullets.add(Bullet(
            _player + const Offset(9, -14), const Offset(0, -speed),
            friendly: true));
      default:
        _bullets.add(Bullet(
            _player + const Offset(0, -24), const Offset(0, -speed),
            friendly: true));
        _bullets.add(Bullet(_player + const Offset(-11, -12),
            const Offset(-130, -speed),
            friendly: true));
        _bullets.add(Bullet(_player + const Offset(11, -12),
            const Offset(130, -speed),
            friendly: true));
    }
  }

  void _enemyShoot(Enemy e) {
    final dir = (_player - e.pos);
    final dist = dir.distance == 0 ? 1.0 : dir.distance;
    _bullets.add(Bullet(e.pos + const Offset(0, 16), (dir / dist) * 240,
        friendly: false));
  }

  void _spawnEnemy() {
    final roll = _rng.nextDouble();
    final EnemyKind kind;
    if (_level >= 4 && roll < 0.12) {
      kind = EnemyKind.tank;
    } else if (_level >= 3 && roll < 0.3) {
      kind = EnemyKind.kamikaze;
    } else if (_level >= 2 && roll < 0.55) {
      kind = EnemyKind.zigzag;
    } else {
      kind = EnemyKind.normal;
    }
    final x = 30 + _rng.nextDouble() * (_size.width - 60);
    final speedBase = 95 + _level * 14.0;
    final (int hp, double speed) = switch (kind) {
      EnemyKind.normal => (1, speedBase * (0.85 + _rng.nextDouble() * 0.4)),
      EnemyKind.zigzag => (2, speedBase * (0.8 + _rng.nextDouble() * 0.3)),
      EnemyKind.kamikaze => (1, speedBase * 1.25),
      EnemyKind.tank => (7 + _level, speedBase * 0.42),
    };
    _enemies.add(Enemy(
      pos: Offset(x, -30),
      kind: kind,
      hp: hp,
      maxHp: hp,
      speed: speed,
      phase: _rng.nextDouble() * math.pi * 2,
    ));
  }

  void _explode(Offset at, Color color, {int count = 16}) {
    for (int i = 0; i < count; i++) {
      final angle = _rng.nextDouble() * math.pi * 2;
      final sp = 60 + _rng.nextDouble() * 220;
      _particles.add(Particle(
        at,
        Offset(math.cos(angle) * sp, math.sin(angle) * sp),
        0.35 + _rng.nextDouble() * 0.5,
        color,
        2 + _rng.nextDouble() * 3.5,
      ));
    }
  }

  void _collide() {
    // Player bullets vs enemies
    final deadBullets = <Bullet>{};
    final deadEnemies = <Enemy>{};
    for (final b in _bullets.where((b) => b.friendly)) {
      for (final e in _enemies) {
        if (deadEnemies.contains(e)) continue;
        if ((b.pos - e.pos).distance < e.radius + 5) {
          deadBullets.add(b);
          e.hp -= 1;
          if (e.hp <= 0) {
            deadEnemies.add(e);
            SoundFx.instance.play('explosion');
            _kills += 1;
            if (_kills % 15 == 0) SoundFx.instance.play('levelup');
            _score += e.scoreValue;
            _explode(e.pos, _enemyColor(e.kind),
                count: e.kind == EnemyKind.tank ? 34 : 16);
            _maybeDrop(e.pos);
          } else {
            _explode(b.pos, Colors.white70, count: 3);
          }
          break;
        }
      }
    }
    _bullets.removeWhere(deadBullets.contains);
    _enemies.removeWhere(deadEnemies.contains);

    // Enemy bullets vs player
    if (_invulnTimer <= 0) {
      for (final b in _bullets.where((b) => !b.friendly)) {
        if ((b.pos - _player).distance < 18) {
          _bullets.remove(b);
          _hitPlayer();
          break;
        }
      }
    }

    // Enemies vs player
    if (_invulnTimer <= 0) {
      for (final e in List<Enemy>.of(_enemies)) {
        if ((e.pos - _player).distance < e.radius + 16) {
          _enemies.remove(e);
          _explode(e.pos, _enemyColor(e.kind), count: 22);
          _hitPlayer();
          break;
        }
      }
    }

    // Power-ups vs player
    for (final p in List<PowerUp>.of(_powerUps)) {
      if ((p.pos - _player).distance < 30) {
        _powerUps.remove(p);
        SoundFx.instance.play('powerup');
        _applyPower(p.kind);
      }
    }
  }

  Color _enemyColor(EnemyKind kind) => switch (kind) {
        EnemyKind.normal => const Color(0xFFF87171),
        EnemyKind.zigzag => const Color(0xFFFB923C),
        EnemyKind.kamikaze => const Color(0xFFE879F9),
        EnemyKind.tank => const Color(0xFFA78BFA),
      };

  void _maybeDrop(Offset at) {
    if (_rng.nextDouble() > 0.13) return;
    final roll = _rng.nextDouble();
    final kind = roll < 0.55
        ? PowerKind.weapon
        : (roll < 0.85 ? PowerKind.shield : PowerKind.life);
    _powerUps.add(PowerUp(at, kind));
  }

  void _applyPower(PowerKind kind) {
    HapticFeedback.selectionClick();
    switch (kind) {
      case PowerKind.weapon:
        if (_weapon < 3) _weapon += 1;
        _score += 15;
      case PowerKind.shield:
        _shieldTimer = 8;
      case PowerKind.life:
        if (_lives < 5) _lives += 1;
    }
    _explode(_player, const Color(0xFFFACC15), count: 10);
  }

  void _hitPlayer() {
    if (_shieldTimer > 0) {
      _explode(_player, const Color(0xFF38BDF8), count: 12);
      return;
    }
    HapticFeedback.mediumImpact();
    SoundFx.instance.play('hit');
    _explode(_player, const Color(0xFF38BDF8), count: 26);
    _lives -= 1;
    _weapon = 1;
    if (_lives <= 0) {
      _gameOver = true;
      SoundFx.instance.play('gameover');
      _saveBest();
    } else {
      _invulnTimer = 2.2;
    }
  }

  void _onPan(DragUpdateDetails d) {
    if (_paused || _gameOver) return;
    setState(() {
      _player = Offset(
        (_player.dx + d.delta.dx * 1.25).clamp(22, _size.width - 22),
        (_player.dy + d.delta.dy * 1.25).clamp(60, _size.height - 26),
      );
      _tilt = (d.delta.dx * 0.012).clamp(-0.45, 0.45);
    });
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
                onPanUpdate: _onPan,
                child: CustomPaint(
                  size: Size.infinite,
                  painter: _GamePainter(
                    stars: _stars,
                    player: _player,
                    tilt: _tilt,
                    bullets: _bullets,
                    enemies: _enemies,
                    particles: _particles,
                    powerUps: _powerUps,
                    shield: _shieldTimer > 0,
                    invuln: _invulnTimer > 0,
                    gameOver: _gameOver,
                  ),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'স্কোর: $_score',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'সেরা: ${math.max(_best, _score)}  •  লেভেল: $_level',
                            style: const TextStyle(
                                fontSize: 13, color: Colors.white70),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: <Widget>[
                              for (int i = 0; i < _lives; i++)
                                const Icon(Icons.favorite,
                                    size: 18, color: Color(0xFFF87171)),
                              if (_shieldTimer > 0)
                                const Padding(
                                  padding: EdgeInsets.only(left: 6),
                                  child: Icon(Icons.shield,
                                      size: 18, color: Color(0xFF38BDF8)),
                                ),
                            ],
                          ),
                        ],
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () =>
                            setState(() => _paused = !_paused),
                        icon: Icon(_paused ? Icons.play_arrow : Icons.pause,
                            color: Colors.white),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.home, color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
              if (_paused && !_gameOver)
                _OverlayCard(
                  title: 'বিরতি',
                  subtitle: 'স্কোর: $_score',
                  primaryLabel: 'আবার খেলো',
                  onPrimary: () => setState(() => _paused = false),
                  secondaryLabel: 'মেনুতে ফিরো',
                  onSecondary: () => Navigator.of(context).pop(),
                ),
              if (_gameOver)
                _OverlayCard(
                  title: 'খেলা শেষ!',
                  subtitle:
                      'তোমার স্কোর: $_score\nসেরা স্কোর: ${math.max(_best, _score)}\nলেভেল: $_level',
                  primaryLabel: 'আবার খেলো',
                  onPrimary: () => setState(_reset),
                  secondaryLabel: 'মেনুতে ফিরো',
                  onSecondary: () => Navigator.of(context).pop(),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _OverlayCard extends StatelessWidget {
  const _OverlayCard({
    required this.title,
    required this.subtitle,
    required this.primaryLabel,
    required this.onPrimary,
    required this.secondaryLabel,
    required this.onSecondary,
  });

  final String title;
  final String subtitle;
  final String primaryLabel;
  final VoidCallback onPrimary;
  final String secondaryLabel;
  final VoidCallback onSecondary;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.55),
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
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF38BDF8),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: Colors.white70),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: onPrimary,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    backgroundColor: const Color(0xFF0284C7),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    primaryLabel,
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: onSecondary,
                child: Text(secondaryLabel,
                    style: const TextStyle(color: Colors.white70)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Painter
// ---------------------------------------------------------------------------

class _GamePainter extends CustomPainter {
  _GamePainter({
    required this.stars,
    required this.player,
    required this.tilt,
    required this.bullets,
    required this.enemies,
    required this.particles,
    required this.powerUps,
    required this.shield,
    required this.invuln,
    required this.gameOver,
  });

  final List<StarDot> stars;
  final Offset player;
  final double tilt;
  final List<Bullet> bullets;
  final List<Enemy> enemies;
  final List<Particle> particles;
  final List<PowerUp> powerUps;
  final bool shield;
  final bool invuln;
  final bool gameOver;

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[Color(0xFF0B1030), Color(0xFF050816)],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, bg);

    final starPaint = Paint()..color = Colors.white;
    for (final s in stars) {
      starPaint.color = Colors.white.withValues(alpha: 0.35 + s.size * 0.2);
      canvas.drawCircle(s.pos, s.size, starPaint);
    }

    // Power-ups
    for (final p in powerUps) {
      _drawPowerUp(canvas, p);
    }

    // Enemies
    for (final e in enemies) {
      _drawEnemy(canvas, e);
    }

    // Bullets
    for (final b in bullets) {
      final paint = Paint()
        ..color = b.friendly
            ? const Color(0xFFFDE68A)
            : const Color(0xFFF87171);
      if (b.friendly) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: b.pos, width: 5, height: 14),
            const Radius.circular(3),
          ),
          paint,
        );
      } else {
        canvas.drawCircle(b.pos, 5, paint);
        canvas.drawCircle(
          b.pos,
          8,
          Paint()..color = const Color(0xFFF87171).withValues(alpha: 0.3),
        );
      }
    }

    // Player (blink while invulnerable)
    if (!gameOver) {
      final blinkOff = invuln && (DateTime.now().millisecond ~/ 120).isEven;
      if (!blinkOff) {
        drawPlayerShip(canvas, player, 20, tilt);
      }
      if (shield) {
        canvas.drawCircle(
          player,
          34,
          Paint()
            ..color = const Color(0xFF38BDF8).withValues(alpha: 0.35)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3,
        );
        canvas.drawCircle(
          player,
          34,
          Paint()..color = const Color(0xFF38BDF8).withValues(alpha: 0.08),
        );
      }
    }

    // Particles
    for (final p in particles) {
      canvas.drawCircle(
        p.pos,
        p.size,
        Paint()..color = p.color.withValues(alpha: p.life.clamp(0, 1)),
      );
    }
  }

  void _drawEnemy(Canvas canvas, Enemy e) {
    final r = e.radius;
    final color = switch (e.kind) {
      EnemyKind.normal => const Color(0xFFF87171),
      EnemyKind.zigzag => const Color(0xFFFB923C),
      EnemyKind.kamikaze => const Color(0xFFE879F9),
      EnemyKind.tank => const Color(0xFFA78BFA),
    };
    canvas.save();
    canvas.translate(e.pos.dx, e.pos.dy);
    canvas.rotate(math.pi); // face downward

    final wingPaint = Paint()..color = color.withValues(alpha: 0.75);
    final leftWing = Path()
      ..moveTo(-r * 0.25, r * 0.1)
      ..lineTo(-r * 1.05, r * 0.75)
      ..lineTo(-r * 0.3, r * 0.65)
      ..close();
    final rightWing = Path()
      ..moveTo(r * 0.25, r * 0.1)
      ..lineTo(r * 1.05, r * 0.75)
      ..lineTo(r * 0.3, r * 0.65)
      ..close();
    canvas.drawPath(leftWing, wingPaint);
    canvas.drawPath(rightWing, wingPaint);

    final body = Path()
      ..moveTo(0, -r)
      ..quadraticBezierTo(r * 0.45, -r * 0.1, r * 0.32, r * 0.6)
      ..lineTo(-r * 0.32, r * 0.6)
      ..quadraticBezierTo(-r * 0.45, -r * 0.1, 0, -r)
      ..close();
    canvas.drawPath(body, Paint()..color = color);
    canvas.drawCircle(
      Offset(0, -r * 0.15),
      r * 0.18,
      Paint()..color = const Color(0xFF1F2937),
    );
    canvas.restore();

    // HP bar for multi-hp enemies
    if (e.maxHp > 1) {
      final w = r * 1.6;
      final frac = e.hp / e.maxHp;
      final top = e.pos.dy - r - 12;
      canvas.drawRect(
        Rect.fromLTWH(e.pos.dx - w / 2, top, w, 4),
        Paint()..color = Colors.white24,
      );
      canvas.drawRect(
        Rect.fromLTWH(e.pos.dx - w / 2, top, w * frac, 4),
        Paint()..color = const Color(0xFF4ADE80),
      );
    }
  }

  void _drawPowerUp(Canvas canvas, PowerUp p) {
    final (Color color, String label) = switch (p.kind) {
      PowerKind.weapon => (const Color(0xFFFACC15), 'W'),
      PowerKind.shield => (const Color(0xFF38BDF8), 'S'),
      PowerKind.life => (const Color(0xFFF87171), '+'),
    };
    canvas.drawCircle(
      p.pos,
      15,
      Paint()..color = color.withValues(alpha: 0.25),
    );
    canvas.drawCircle(
      p.pos,
      12,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
    final tp = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          color: color,
          fontSize: 15,
          fontWeight: FontWeight.w900,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, p.pos - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _GamePainter oldDelegate) => true;
}
