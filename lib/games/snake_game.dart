import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/effects.dart';
import '../utils/sound_manager.dart';

class SnakeGame extends StatefulWidget {
  final bool wrapAround;
  const SnakeGame({super.key, required this.wrapAround});

  @override
  State<SnakeGame> createState() => _SnakeGameState();
}

class _SnakeGameState extends State<SnakeGame>
    with SingleTickerProviderStateMixin {
  static const int cols = 20;
  static const int rows = 32;

  // Snake state
  List<int> snake = [];
  int dir = 1; // 1=right, -1=left, cols=down, -cols=up
  int _nextDir = 1;
  int food = 0;
  int score = 0;
  int highScore = 0;
  bool running = false;
  bool gameOver = false;
  bool showConfetti = false;

  Timer? _timer;
  int get _speed => max(80, 300 - score * 8);

  late AnimationController _headBobCtrl;

  @override
  void initState() {
    super.initState();
    _headBobCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 200))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _headBobCtrl.dispose();
    super.dispose();
  }

  void _start() {
    final mid = (rows ~/ 2) * cols + cols ~/ 2;
    snake = [mid, mid - 1, mid - 2];
    dir = 1;
    _nextDir = 1;
    score = 0;
    gameOver = false;
    _spawnFood();
    _scheduleTimer();
    setState(() => running = true);
  }

  void _scheduleTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(Duration(milliseconds: _speed), (_) => _step());
  }

  void _spawnFood() {
    final rng = Random();
    do {
      food = rng.nextInt(rows * cols);
    } while (snake.contains(food));
  }

  void _step() {
    if (!mounted) return;
    dir = _nextDir;
    final head = snake.first;
    int next = head + dir;

    // Wall check
    final headRow = head ~/ cols;
    final headCol = head % cols;

    if (dir == 1 && headCol == cols - 1) {
      // Right wall
      if (!widget.wrapAround) { _die(); return; }
      next = headRow * cols;
    } else if (dir == -1 && headCol == 0) {
      // Left wall
      if (!widget.wrapAround) { _die(); return; }
      next = headRow * cols + cols - 1;
    } else if (dir == cols && headRow == rows - 1) {
      // Bottom wall
      if (!widget.wrapAround) { _die(); return; }
      next = headCol;
    } else if (dir == -cols && headRow == 0) {
      // Top wall
      if (!widget.wrapAround) { _die(); return; }
      next = (rows - 1) * cols + headCol;
    }

    // Self collision
    if (snake.sublist(1).contains(next)) {
      _die();
      return;
    }

    final ate = next == food;
    setState(() {
      snake.insert(0, next);
      if (ate) {
        score++;
        sfx.play(GameSound.eat);
        _spawnFood();
        _scheduleTimer(); // speed up
      } else {
        snake.removeLast();
      }
    });
  }

  void _die() {
    _timer?.cancel();
    sfx.play(GameSound.lose);
    HapticFeedback.vibrate();
    if (score > highScore) {
      highScore = score;
      showConfetti = true;
      sfx.play(GameSound.win);
    }
    setState(() { gameOver = true; running = false; });
    Future.delayed(const Duration(milliseconds: 100),
        () => setState(() => showConfetti = false));
  }

  void _changeDir(int d) {
    // Prevent 180-degree reverse
    if ((d == 1 && dir == -1) || (d == -1 && dir == 1)) return;
    if ((d == cols && dir == -cols) || (d == -cols && dir == cols)) return;
    _nextDir = d;
    HapticFeedback.selectionClick();
  }

  Color _cellColor(int idx) {
    if (idx == snake.first) return const Color(0xFF76FF03); // head
    if (snake.contains(idx)) {
      final pos = snake.indexOf(idx);
      final t = pos / snake.length;
      return Color.lerp(
          const Color(0xFF64DD17), const Color(0xFF1B5E20), t)!;
    }
    if (idx == food) return Colors.redAccent;
    return Colors.transparent;
  }

  @override
  Widget build(BuildContext context) {
    final accentColor = widget.wrapAround
        ? const Color(0xFFE65100)
        : const Color(0xFFBF360C);

    return Scaffold(
      backgroundColor: const Color(0xFF050A05),
      appBar: AppBar(
        backgroundColor: accentColor,
        foregroundColor: Colors.white,
        title: Text(widget.wrapAround ? '🌀 Snake (Wrap)' : '💥 Snake (Wall)'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: Row(
                children: [
                  const Icon(Icons.emoji_events, size: 16),
                  const SizedBox(width: 4),
                  Text('$highScore',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16)),
                ],
              ),
            ),
          ),
        ],
      ),
      body: ConfettiBurst(
        trigger: showConfetti,
        child: Column(
          children: [
            // Score bar
            Container(
              padding:
                  const EdgeInsets.symmetric(vertical: 8, horizontal: 20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                    colors: [accentColor, accentColor.withOpacity(0.6)]),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Text('🍎', style: TextStyle(fontSize: 18)),
                      const SizedBox(width: 8),
                      Text('Score: $score',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                  Text(
                    widget.wrapAround
                        ? '🌀 Wrap mode'
                        : '💥 Wall mode',
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 12),
                  ),
                ],
              ),
            ),

            // Game board
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Grid
                  AspectRatio(
                    aspectRatio: cols / rows,
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(
                            color: accentColor.withOpacity(0.5),
                            width: 2),
                        color: const Color(0xFF081008),
                        boxShadow: [
                          BoxShadow(
                              color: accentColor.withOpacity(0.2),
                              blurRadius: 20,
                              spreadRadius: 2)
                        ],
                      ),
                      child: running || gameOver
                          ? CustomPaint(
                              painter: _SnakePainter(
                                snake: snake,
                                food: food,
                                cols: cols,
                                rows: rows,
                                accentColor: accentColor,
                                headBob: _headBobCtrl.value,
                              ),
                              child: Container(),
                            )
                          : Center(
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                children: [
                                  const Text('🐍',
                                      style: TextStyle(fontSize: 64)),
                                  const SizedBox(height: 16),
                                  Text(
                                    widget.wrapAround
                                        ? 'Wrap-Around Mode\nSnake passes through walls!'
                                        : 'Wall Crash Mode\nAvoid the walls!',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                        color: Colors.white.withOpacity(0.6),
                                        fontSize: 14),
                                  ),
                                ],
                              ),
                            ),
                    ),
                  ),

                  // Game over overlay
                  if (gameOver)
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.black87,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            score >= highScore && score > 0
                                ? '🏆 New High Score!'
                                : '💀 Game Over!',
                            style: TextStyle(
                              color: score >= highScore && score > 0
                                  ? Colors.amber
                                  : Colors.redAccent,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text('Score: $score',
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 20)),
                          const SizedBox(height: 20),
                          ElevatedButton.icon(
                            onPressed: _start,
                            icon: const Icon(Icons.replay),
                            label: const Text('Play Again'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: accentColor,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 28, vertical: 12),
                              shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(12)),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),

            // Controls
            if (!running && !gameOver)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: TapScale(
                  onTap: _start,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 40, vertical: 16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                          colors: [accentColor, accentColor.withOpacity(0.7)]),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                            color: accentColor.withOpacity(0.4),
                            blurRadius: 12,
                            offset: const Offset(0, 6))
                      ],
                    ),
                    child: const Text(
                      '▶  START',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2),
                    ),
                  ),
                ),
              )
            else if (running)
              _DPad(
                onUp: () => _changeDir(-cols),
                onDown: () => _changeDir(cols),
                onLeft: () => _changeDir(-1),
                onRight: () => _changeDir(1),
              ),
          ],
        ),
      ),
    );
  }
}

// ─── Custom painter for snake ─────────────────────────────────────
class _SnakePainter extends CustomPainter {
  final List<int> snake;
  final int food, cols, rows;
  final Color accentColor;
  final double headBob;

  _SnakePainter({
    required this.snake,
    required this.food,
    required this.cols,
    required this.rows,
    required this.accentColor,
    required this.headBob,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cw = size.width / cols;
    final ch = size.height / rows;

    // Draw food with glow
    final fc = food % cols;
    final fr = food ~/ cols;
    final foodRect = Rect.fromLTWH(fc * cw + 1, fr * ch + 1, cw - 2, ch - 2);
    canvas.drawCircle(
        foodRect.center,
        min(cw, ch) * 0.4,
        Paint()
          ..color = Colors.red.withOpacity(0.3)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
    canvas.drawCircle(
        foodRect.center,
        min(cw, ch) * 0.36,
        Paint()..color = Colors.redAccent);

    // Draw snake body
    for (int i = snake.length - 1; i >= 0; i--) {
      final idx = snake[i];
      final c = idx % cols;
      final r = idx ~/ cols;
      final t = i / snake.length;
      final color = Color.lerp(
          const Color(0xFF76FF03), const Color(0xFF1B5E20), t)!;
      final rect = Rect.fromLTWH(
          c * cw + 1, r * ch + 1, cw - 2, ch - 2);

      if (i == 0) {
        // Head with slight scale bob
        final scale = 1.0 + headBob * 0.08;
        canvas.save();
        canvas.translate(rect.center.dx, rect.center.dy);
        canvas.scale(scale);
        canvas.translate(-rect.center.dx, -rect.center.dy);
        final rr = RRect.fromRectAndRadius(rect, Radius.circular(cw * 0.4));
        canvas.drawRRect(rr, Paint()..color = color);
        // Eyes
        final eyeR = cw * 0.1;
        canvas.drawCircle(
            rect.center.translate(-cw * 0.15, -ch * 0.1),
            eyeR,
            Paint()..color = Colors.black);
        canvas.drawCircle(
            rect.center.translate(cw * 0.15, -ch * 0.1),
            eyeR,
            Paint()..color = Colors.black);
        canvas.restore();
      } else {
        final rr = RRect.fromRectAndRadius(
            rect, Radius.circular(cw * 0.3));
        canvas.drawRRect(rr, Paint()..color = color);
      }
    }
  }

  @override
  bool shouldRepaint(_SnakePainter old) => true;
}

// ─── D-pad controls ───────────────────────────────────────────────
class _DPad extends StatelessWidget {
  final VoidCallback onUp, onDown, onLeft, onRight;
  const _DPad(
      {required this.onUp,
      required this.onDown,
      required this.onLeft,
      required this.onRight});

  @override
  Widget build(BuildContext context) {
    const sz = 54.0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        children: [
          _DBtn(icon: Icons.keyboard_arrow_up, size: sz, onTap: onUp),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _DBtn(icon: Icons.keyboard_arrow_left, size: sz, onTap: onLeft),
              const SizedBox(width: sz),
              _DBtn(
                  icon: Icons.keyboard_arrow_right, size: sz, onTap: onRight),
            ],
          ),
          _DBtn(icon: Icons.keyboard_arrow_down, size: sz, onTap: onDown),
        ],
      ),
    );
  }
}

class _DBtn extends StatelessWidget {
  final IconData icon;
  final double size;
  final VoidCallback onTap;
  const _DBtn({required this.icon, required this.size, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return TapScale(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withOpacity(0.15)),
        ),
        child: Icon(icon, color: Colors.white70, size: 30),
      ),
    );
  }
}
