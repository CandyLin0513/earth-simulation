import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

void main() {
  runApp(const EarthSimulationApp());
}

class EarthSimulationApp extends StatelessWidget {
  const EarthSimulationApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '地球誕生模擬',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Colors.black,
      ),
      home: const SimulationScreen(),
    );
  }
}

// ============== 階段定義 ==============
enum SimulationStage {
  bigBang('大爆炸', '138億年前', '一切從一個奇點開始'),
  stellarNebula('星雲形成', '130億年前', '氣體和塵埃開始聚集'),
  solarSystem('太陽系形成', '46億年前', '太陽誕生，行星開始形成'),
  protoEarth('原始地球', '45億年前', '地球的原始形態'),
  magmaOcean('岩漿海洋', '44億年前', '地球表面充滿熔岩'),
  crustForm('地殼形成', '42億年前', '岩漿冷卻，陸地出現'),
  oceanForm('海洋形成', '41億年前', '水蒸氣凝結，海洋誕生'),
  lifeAppear('生命出現', '38億年前', '最原始的生命誕生');

  final String name;
  final String time;
  final String description;

  const SimulationStage(this.name, this.time, this.description);
}

// ============== 粒子系統 ==============
class Particle {
  double x, y;
  double vx, vy;
  double life;
  double maxLife;
  Color color;
  double size;

  Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.life,
    required this.maxLife,
    required this.color,
    this.size = 2,
  });

  bool get isDead => life <= 0;

  void update(double dt) {
    x += vx * dt;
    y += vy * dt;
    life -= dt;
  }
}

// ============== 天體物件 ==============
class CelestialBody {
  double x, y;
  double radius;
  Color color;
  double rotation;
  double rotationSpeed;
  bool hasRings;
  List<CelestialBody> moons;

  CelestialBody({
    required this.x,
    required this.y,
    required this.radius,
    required this.color,
    this.rotation = 0,
    this.rotationSpeed = 0,
    this.hasRings = false,
    List<CelestialBody>? moons,
  }) : moons = moons ?? [];
}

// ============== 主遊戲畫面 ==============
class SimulationScreen extends StatefulWidget {
  const SimulationScreen({super.key});

  @override
  State<SimulationScreen> createState() => _SimulationScreenState();
}

class _SimulationScreenState extends State<SimulationScreen>
    with TickerProviderStateMixin {
  // 當前階段
  SimulationStage _currentStage = SimulationStage.bigBang;

  // 粒子系統
  final List<Particle> _particles = [];
  final Random _random = Random();

  // 天體
  CelestialBody? _sun;
  CelestialBody? _earth;
  List<CelestialBody> _planets = [];

  // 時間進度 (0.0 - 1.0)
  double _progress = 0.0;

  // 動畫控制器
  late Ticker _ticker;
  double _lastTime = 0;

  // 銀河效果
  double _galaxyRotation = 0;

  @override
  void initState() {
    super.initState();
    _initStage(_currentStage);
    _ticker = createTicker(_onTick)..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _onTick(Duration elapsed) {
    final t = elapsed.inMilliseconds / 1000.0;
    final dt = t - _lastTime;
    _lastTime = t;
    _update(dt);
    setState(() {});
  }

  void _update(double dt) {
    // 根據階段更新
    switch (_currentStage) {
      case SimulationStage.bigBang:
        _updateBigBang(dt);
        break;
      case SimulationStage.stellarNebula:
        _updateNebula(dt);
        break;
      case SimulationStage.solarSystem:
      case SimulationStage.protoEarth:
      case SimulationStage.magmaOcean:
      case SimulationStage.crustForm:
      case SimulationStage.oceanForm:
      case SimulationStage.lifeAppear:
        _updateSolarSystem(dt);
        break;
    }

    // 更新銀河旋轉
    _galaxyRotation += dt * 0.02;
  }

  void _initStage(SimulationStage stage) {
    _particles.clear();
    _planets.clear();
    _sun = null;
    _earth = null;
    _progress = 0.0;

    switch (stage) {
      case SimulationStage.bigBang:
        _initBigBang();
        break;
      case SimulationStage.stellarNebula:
        _initNebula();
        break;
      case SimulationStage.solarSystem:
        _initSolarSystem();
        break;
      case SimulationStage.protoEarth:
        _initProtoEarth();
        break;
      case SimulationStage.magmaOcean:
        _initMagmaOcean();
        break;
      case SimulationStage.crustForm:
        _initCrustForm();
        break;
      case SimulationStage.oceanForm:
        _initOceanForm();
        break;
      case SimulationStage.lifeAppear:
        _initLifeAppear();
        break;
    }
  }

  // ============== 大爆炸 ==============
  void _initBigBang() {
    for (int i = 0; i < 500; i++) {
      final angle = _random.nextDouble() * 2 * pi;
      final speed = 50 + _random.nextDouble() * 150;
      _particles.add(Particle(
        x: 0,
        y: 0,
        vx: cos(angle) * speed,
        vy: sin(angle) * speed,
        life: 5 + _random.nextDouble() * 10,
        maxLife: 15,
        color: _getBigBangColor(_random.nextDouble()),
        size: 1 + _random.nextDouble() * 3,
      ));
    }
  }

  Color _getBigBangColor(double t) {
    if (t < 0.3) return Colors.white;
    if (t < 0.5) return Colors.yellow;
    if (t < 0.7) return Colors.orange;
    if (t < 0.9) return Colors.red;
    return Colors.deepOrange;
  }

  void _updateBigBang(double dt) {
    for (var p in _particles) {
      p.update(dt);
    }
    _particles.removeWhere((p) => p.isDead);

    // 持續產生新粒子
    if (_random.nextDouble() < 0.3) {
      final angle = _random.nextDouble() * 2 * pi;
      final speed = 30 + _random.nextDouble() * 80;
      _particles.add(Particle(
        x: _random.nextDouble() * 20 - 10,
        y: _random.nextDouble() * 20 - 10,
        vx: cos(angle) * speed,
        vy: sin(angle) * speed,
        life: 3 + _random.nextDouble() * 5,
        maxLife: 8,
        color: _getBigBangColor(_random.nextDouble()),
        size: 1 + _random.nextDouble() * 2,
      ));
    }
  }

  // ============== 星雲 ==============
  void _initNebula() {
    // 創建旋轉的星雲
    for (int i = 0; i < 300; i++) {
      final angle = _random.nextDouble() * 2 * pi;
      final dist = 50 + _random.nextDouble() * 200;
      _particles.add(Particle(
        x: cos(angle) * dist,
        y: sin(angle) * dist,
        vx: 0,
        vy: 0,
        life: 100,
        maxLife: 100,
        color: _getNebulaColor(_random.nextDouble()),
        size: 2 + _random.nextDouble() * 4,
      ));
    }
  }

  Color _getNebulaColor(double t) {
    if (t < 0.25) return Colors.purple.shade300;
    if (t < 0.5) return Colors.pink.shade300;
    if (t < 0.75) return Colors.blue.shade300;
    return Colors.cyan.shade200;
  }

  void _updateNebula(double dt) {
    _galaxyRotation += dt * 0.1;
    for (var p in _particles) {
      // 螺旋運動
      final angle = atan2(p.y, p.x) + dt * 0.2;
      final dist = sqrt(p.x * p.x + p.y * p.y);
      p.x = cos(angle) * dist;
      p.y = sin(angle) * dist;

      // 緩慢向中心聚集
      if (dist > 30) {
        p.x -= cos(angle) * dt * 2;
        p.y -= sin(angle) * dt * 2;
      }
    }
  }

  // ============== 太陽系 ==============
  void _initSolarSystem() {
    // 太陽
    _sun = CelestialBody(
      x: 0,
      y: 0,
      radius: 50,
      color: Colors.orange,
      rotationSpeed: 0.5,
    );

    // 行星
    _planets = [
      CelestialBody(
        x: 120,
        y: 0,
        radius: 8,
        color: Colors.grey.shade700,
        rotationSpeed: 2.0,
      ),
      CelestialBody(
        x: 170,
        y: 0,
        radius: 12,
        color: Colors.orange.shade300,
        rotationSpeed: 1.5,
      ),
      CelestialBody(
        x: 230,
        y: 0,
        radius: 15,
        color: Colors.blue.shade600,
        rotationSpeed: 1.0,
        moons: [
          CelestialBody(x: 25, y: 0, radius: 4, color: Colors.grey),
        ],
      ),
      CelestialBody(
        x: 300,
        y: 0,
        radius: 10,
        color: Colors.red.shade400,
        rotationSpeed: 0.8,
      ),
    ];

    // 小行星
    for (int i = 0; i < 50; i++) {
      final angle = _random.nextDouble() * 2 * pi;
      final dist = 250 + _random.nextDouble() * 50;
      _particles.add(Particle(
        x: cos(angle) * dist,
        y: sin(angle) * dist,
        vx: 0,
        vy: 0,
        life: 1000,
        maxLife: 1000,
        color: Colors.grey.shade600,
        size: 1 + _random.nextDouble() * 2,
      ));
    }
  }

  void _updateSolarSystem(double dt) {
    // 太陽旋轉
    _sun?.rotation += dt * _sun!.rotationSpeed;

    // 行星公轉
    for (var planet in _planets) {
      planet.rotation += dt * planet.rotationSpeed;
      final x = planet.x * cos(planet.rotation);
      final y = planet.y * sin(planet.rotation);
      planet.x = x;
      planet.y = y;

      // 衛星
      for (var moon in planet.moons) {
        moon.rotation += dt * 3;
      }
    }
  }

  // ============== 原始地球 ==============
  void _initProtoEarth() {
    _earth = CelestialBody(
      x: 0,
      y: 0,
      radius: 60,
      color: Colors.orange.shade800,
      rotationSpeed: 0.1,
    );
  }

  void _updateProtoEarth(double dt) {
    _earth?.rotation += dt * 0.1;
  }

  // ============== 岩漿海洋 ==============
  void _initMagmaOcean() {
    _earth = CelestialBody(
      x: 0,
      y: 0,
      radius: 60,
      color: Colors.red.shade900,
      rotationSpeed: 0.05,
    );

    // 岩漿粒子
    for (int i = 0; i < 100; i++) {
      final angle = _random.nextDouble() * 2 * pi;
      final dist = 60 + _random.nextDouble() * 20;
      _particles.add(Particle(
        x: cos(angle) * dist,
        y: sin(angle) * dist,
        vx: _random.nextDouble() * 10 - 5,
        vy: -_random.nextDouble() * 20 - 10,
        life: 1 + _random.nextDouble() * 2,
        maxLife: 3,
        color: Colors.orange,
        size: 2 + _random.nextDouble() * 3,
      ));
    }
  }

  void _updateMagmaOcean(double dt) {
    _earth?.rotation += dt * 0.05;

    for (var p in _particles) {
      p.update(dt);
      if (p.isDead) {
        // 重新生成
        final angle = _random.nextDouble() * 2 * pi;
        final dist = 60 + _random.nextDouble() * 20;
        p.x = cos(angle) * dist;
        p.y = sin(angle) * dist;
        p.vx = _random.nextDouble() * 10 - 5;
        p.vy = -_random.nextDouble() * 20 - 10;
        p.life = p.maxLife;
      }
    }
  }

  // ============== 地殼形成 ==============
  void _initCrustForm() {
    _earth = CelestialBody(
      x: 0,
      y: 0,
      radius: 60,
      color: Colors.grey.shade800,
      rotationSpeed: 0.05,
    );
  }

  void _updateCrustForm(double dt) {
    _earth?.rotation += dt * 0.05;
  }

  // ============== 海洋形成 ==============
  void _initOceanForm() {
    _earth = CelestialBody(
      x: 0,
      y: 0,
      radius: 60,
      color: Colors.blue.shade700,
      rotationSpeed: 0.05,
    );
  }

  void _updateOceanForm(double dt) {
    _earth?.rotation += dt * 0.05;
  }

  // ============== 生命出現 ==============
  void _initLifeAppear() {
    _earth = CelestialBody(
      x: 0,
      y: 0,
      radius: 60,
      color: Colors.blue.shade600,
      rotationSpeed: 0.05,
    );

    // 早期生命粒子
    for (int i = 0; i < 30; i++) {
      final angle = _random.nextDouble() * 2 * pi;
      final dist = 50 + _random.nextDouble() * 30;
      _particles.add(Particle(
        x: cos(angle) * dist,
        y: sin(angle) * dist,
        vx: _random.nextDouble() * 5 - 2.5,
        vy: _random.nextDouble() * 5 - 2.5,
        life: 5 + _random.nextDouble() * 5,
        maxLife: 10,
        color: Colors.green.shade300,
        size: 2 + _random.nextDouble() * 2,
      ));
    }
  }

  void _updateLifeAppear(double dt) {
    _earth?.rotation += dt * 0.05;

    for (var p in _particles) {
      p.update(dt);
      if (p.isDead) {
        final angle = _random.nextDouble() * 2 * pi;
        final dist = 50 + _random.nextDouble() * 30;
        p.x = cos(angle) * dist;
        p.y = sin(angle) * dist;
        p.life = p.maxLife;
      }
    }
  }

  void _changeStage(SimulationStage stage) {
    setState(() {
      _currentStage = stage;
      _initStage(stage);
    });
  }

  // ============== 繪製 ==============
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 星空背景
          CustomPaint(
            size: Size.infinite,
            painter: StarFieldPainter(),
          ),

          // 主模擬區域
          GestureDetector(
            onPanUpdate: (details) {
              // 可以用拖曳來旋轉視角
            },
            child: Center(
              child: CustomPaint(
                size: const Size(400, 400),
                painter: SimulationPainter(
                  particles: _particles,
                  sun: _sun,
                  earth: _earth,
                  planets: _planets,
                  stage: _currentStage,
                  galaxyRotation: _galaxyRotation,
                ),
              ),
            ),
          ),

          // 頂部資訊
          Positioned(
            top: 50,
            left: 20,
            right: 20,
            child: _buildInfoCard(),
          ),

          // 底部時間軸
          Positioned(
            bottom: 30,
            left: 20,
            right: 20,
            child: _buildTimeline(),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.public, color: Colors.blue, size: 24),
              const SizedBox(width: 8),
              Text(
                _currentStage.name,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _currentStage.time,
            style: TextStyle(
              fontSize: 14,
              color: Colors.yellow.shade300,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _currentStage.description,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeline() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        children: [
          // 階段指示器
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: SimulationStage.values.map((stage) {
              final isSelected = stage == _currentStage;
              return GestureDetector(
                onTap: () => _changeStage(stage),
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isSelected ? Colors.blue : Colors.grey.shade700,
                    border: Border.all(
                      color: isSelected ? Colors.white : Colors.grey,
                      width: 2,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          // 滑桿
          SliderTheme(
            data: SliderThemeData(
              activeTrackColor: Colors.blue,
              inactiveTrackColor: Colors.grey.shade700,
              thumbColor: Colors.white,
              overlayColor: Colors.blue.withOpacity(0.3),
            ),
            child: Slider(
              value: _currentStage.index.toDouble(),
              min: 0,
              max: (SimulationStage.values.length - 1).toDouble(),
              divisions: SimulationStage.values.length - 1,
              onChanged: (value) {
                _changeStage(SimulationStage.values[value.round()]);
              },
            ),
          ),
          const SizedBox(height: 8),
          // 階段名稱
          Text(
            '第 ${_currentStage.index + 1} / ${SimulationStage.values.length} 階段',
            style: const TextStyle(color: Colors.white54, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

// ============== 星空背景 painter ==============
class StarFieldPainter extends CustomPainter {
  final Random _random = Random(42);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white;

    for (int i = 0; i < 200; i++) {
      final x = _random.nextDouble() * size.width;
      final y = _random.nextDouble() * size.height;
      final radius = _random.nextDouble() * 1.5;
      paint.color = Colors.white.withOpacity(0.3 + _random.nextDouble() * 0.7);
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ============== 模擬 painter ==============
class SimulationPainter extends CustomPainter {
  final List<Particle> particles;
  final CelestialBody? sun;
  final CelestialBody? earth;
  final List<CelestialBody> planets;
  final SimulationStage stage;
  final double galaxyRotation;

  SimulationPainter({
    required this.particles,
    this.sun,
    this.earth,
    required this.planets,
    required this.stage,
    required this.galaxyRotation,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    switch (stage) {
      case SimulationStage.bigBang:
        _paintBigBang(canvas, center);
        break;
      case SimulationStage.stellarNebula:
        _paintNebula(canvas, center);
        break;
      case SimulationStage.solarSystem:
        _paintSolarSystem(canvas, center);
        break;
      default:
        _paintEarthEvolution(canvas, center);
    }
  }

  void _paintBigBang(Canvas canvas, Offset center) {
    final paint = Paint();

    for (var p in particles) {
      final opacity = (p.life / p.maxLife).clamp(0.0, 1.0);
      paint.color = p.color.withOpacity(opacity);
      canvas.drawCircle(
        Offset(center.dx + p.x * 3, center.dy + p.y * 3),
        p.size,
        paint,
      );
    }
  }

  void _paintNebula(Canvas canvas, Offset center) {
    final paint = Paint();

    // 繪製星雲效果
    for (var p in particles) {
      final dist = sqrt(p.x * p.x + p.y * p.y);
      final opacity = (1 - dist / 250).clamp(0.0, 0.8);
      paint.color = p.color.withOpacity(opacity);
      canvas.drawCircle(
        Offset(center.dx + p.x, center.dy + p.y),
        p.size,
        paint,
      );
    }

    // 中心光暈
    final gradient = RadialGradient(
      colors: [
        Colors.white.withOpacity(0.5),
        Colors.purple.withOpacity(0.3),
        Colors.transparent,
      ],
    );
    paint.shader = gradient.createShader(
      Rect.fromCircle(center: center, radius: 80),
    );
    canvas.drawCircle(center, 80, paint);
  }

  void _paintSolarSystem(Canvas canvas, Offset center) {
    final paint = Paint();

    // 軌道
    paint.color = Colors.white12;
    paint.style = PaintingStyle.stroke;
    paint.strokeWidth = 1;

    if (sun != null) {
      // 行星軌道
      for (var planet in planets) {
        canvas.drawCircle(center, planet.x, paint);
      }

      // 太陽
      final sunGradient = RadialGradient(
        colors: [
          Colors.yellow,
          Colors.orange,
          Colors.red.shade700,
        ],
      );
      paint.shader = sunGradient.createShader(
        Rect.fromCircle(center: center, radius: sun!.radius),
      );
      canvas.drawCircle(center, sun!.radius, paint);

      // 行星
      for (var planet in planets) {
        final px = center.dx + planet.x * cos(planet.rotation);
        final py = center.dy + planet.y * sin(planet.rotation);

        final planetGradient = RadialGradient(
          colors: [
            planet.color,
            planet.color.withOpacity(0.7),
          ],
        );
        paint.shader = planetGradient.createShader(
          Rect.fromCircle(center: Offset(px, py), radius: planet.radius),
        );
        paint.style = PaintingStyle.fill;
        canvas.drawCircle(Offset(px, py), planet.radius, paint);

        // 衛星
        for (var moon in planet.moons) {
          final mx = px + moon.x * cos(moon.rotation);
          final my = py + moon.y * sin(moon.rotation);
          paint.color = moon.color;
          canvas.drawCircle(Offset(mx, my), moon.radius, paint);
        }
      }
    }

    // 小行星
    paint.shader = null;
    paint.style = PaintingStyle.fill;
    for (var p in particles) {
      paint.color = p.color.withOpacity(0.6);
      canvas.drawCircle(
        Offset(center.dx + p.x * cos(galaxyRotation),
               center.dy + p.y * sin(galaxyRotation)),
        p.size,
        paint,
      );
    }
  }

  void _paintEarthEvolution(Canvas canvas, Offset center) {
    final paint = Paint();

    if (earth != null) {
      // 根據階段選擇地球外觀
      Color earthColor;
      List<Color> gradientColors;

      switch (stage) {
        case SimulationStage.protoEarth:
          earthColor = Colors.orange.shade800;
          gradientColors = [Colors.yellow.shade600, Colors.orange.shade800];
          break;
        case SimulationStage.magmaOcean:
          earthColor = Colors.red.shade900;
          gradientColors = [Colors.orange, Colors.red.shade900];
          break;
        case SimulationStage.crustForm:
          earthColor = Colors.grey.shade700;
          gradientColors = [Colors.grey.shade500, Colors.grey.shade800];
          break;
        case SimulationStage.oceanForm:
          earthColor = Colors.blue.shade600;
          gradientColors = [Colors.blue.shade400, Colors.blue.shade800];
          break;
        case SimulationStage.lifeAppear:
          earthColor = Colors.blue.shade600;
          gradientColors = [Colors.blue.shade500, Colors.green.shade800];
          break;
        default:
          earthColor = Colors.blue;
          gradientColors = [Colors.blue.shade400, Colors.blue.shade800];
      }

      // 地球漸層
      final earthGradient = RadialGradient(
        center: const Alignment(-0.3, -0.3),
        colors: gradientColors,
      );
      paint.shader = earthGradient.createShader(
        Rect.fromCircle(center: center, radius: earth!.radius),
      );
      canvas.drawCircle(center, earth!.radius, paint);

      // 大氣層光暈
      paint.shader = null;
      paint.color = Colors.blue.withOpacity(0.2);
      paint.style = PaintingStyle.stroke;
      paint.strokeWidth = 8;
      canvas.drawCircle(center, earth!.radius + 5, paint);

      // 生命粒子
      paint.style = PaintingStyle.fill;
      for (var p in particles) {
        paint.color = p.color.withOpacity(0.8);
        canvas.drawCircle(
          Offset(center.dx + p.x, center.dy + p.y),
          p.size,
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant SimulationPainter oldDelegate) => true;
}
