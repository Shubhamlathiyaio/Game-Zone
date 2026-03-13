import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/effects.dart';
import '../utils/sound_manager.dart';

// ─── Logic (ChangeNotifier) ────────────────────────────────────────
class PuzzleLogic extends ChangeNotifier {
  int n;
  late List<int> tiles;
  late int blank;
  int moves = 0;
  int correctCount = 0;
  bool isWon = false;
  bool isShuffling = false;
  Stopwatch stopwatch = Stopwatch();

  PuzzleLogic(this.n) {
    _init();
  }

  void _init() {
    tiles = List.generate(n * n, (i) => i);
    blank = n * n - 1;
    moves = 0;
    correctCount = 0;
    isWon = false;
    stopwatch
      ..reset()
      ..start();
  }

  Future<void> shuffle() async {
    isShuffling = true;
    notifyListeners();
    _init();
    final rng = Random();
    for (int k = 0; k < 80 * n; k++) {
      final neighbors = _neighbors(blank);
      final next = neighbors[rng.nextInt(neighbors.length)];
      _swap(blank, next);
      if (k % 3 == 0) {
        notifyListeners();
        await Future.delayed(Duration(milliseconds: max(1, 60 ~/ n)));
      }
    }
    moves = 0;
    isShuffling = false;
    stopwatch
      ..reset()
      ..start();
    notifyListeners();
  }

  void tap(int index) {
    if (isShuffling || isWon) return;
    if (!_neighbors(blank).contains(index)) return;
    _swap(blank, index);
    moves++;
    _checkWin();
    notifyListeners();
  }

  void _swap(int a, int b) {
    final tmp = tiles[a];
    tiles[a] = tiles[b];
    tiles[b] = tmp;
    if (tiles[a] == n * n - 1) blank = a;
    if (tiles[b] == n * n - 1) blank = b;
  }

  void _checkWin() {
    int c = 0;
    for (int i = 0; i < n * n; i++) {
      if (tiles[i] == i) c++;
    }
    correctCount = c;
    if (c == n * n) {
      isWon = true;
      stopwatch.stop();
    }
  }

  List<int> _neighbors(int pos) {
    final r = pos ~/ n, c = pos % n;
    final result = <int>[];
    if (r > 0) result.add(pos - n);
    if (r < n - 1) result.add(pos + n);
    if (c > 0) result.add(pos - 1);
    if (c < n - 1) result.add(pos + 1);
    return result;
  }

  bool isCorrect(int index) => tiles[index] == index && index != blank;

  String get elapsed {
    final s = stopwatch.elapsed.inSeconds;
    return '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';
  }

  void changeSize(int newN) {
    n = newN;
    _init();
    notifyListeners();
    shuffle();
  }
}

// ─── Screen ────────────────────────────────────────────────────────
class NumberPuzzleGame extends StatelessWidget {
  final int initialSize;
  const NumberPuzzleGame({super.key, required this.initialSize});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PuzzleLogic(initialSize)..shuffle(),
      child: const _PuzzleScreen(),
    );
  }
}

class _PuzzleScreen extends StatefulWidget {
  const _PuzzleScreen();
  @override
  State<_PuzzleScreen> createState() => _PuzzleScreenState();
}

class _PuzzleScreenState extends State<_PuzzleScreen> {
  bool _showConfetti = false;
  bool _wonPrev = false;

  @override
  Widget build(BuildContext context) {
    final logic = context.watch<PuzzleLogic>();
    final n = logic.n;

    // Trigger confetti once when won
    if (logic.isWon && !_wonPrev) {
      _wonPrev = true;
      sfx.play(GameSound.win);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() => _showConfetti = true);
        Future.delayed(const Duration(milliseconds: 100),
            () => setState(() => _showConfetti = false));
      });
    }
    if (!logic.isWon) _wonPrev = false;

    final double screenW = MediaQuery.of(context).size.width;
    final double screenH = MediaQuery.of(context).size.height;
    final double boardSize =
        (screenH > screenW ? screenW : screenH) - 32;

    return Scaffold(
      backgroundColor: const Color(0xFF0A1A0A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1B5E20),
        foregroundColor: Colors.white,
        title: const Text('🔢 Number Puzzle'),
        actions: [
          // Size picker
          PopupMenuButton<int>(
            icon: const Icon(Icons.grid_on),
            color: const Color(0xFF1A2A1A),
            onSelected: (sz) {
              sfx.play(GameSound.tap);
              context.read<PuzzleLogic>().changeSize(sz);
            },
            itemBuilder: (_) => [3, 4, 5, 6, 7, 8]
                .map((s) => PopupMenuItem(
                      value: s,
                      child: Text(
                        '${s}×$s  ${s <= 3 ? "Easy" : s <= 5 ? "Medium" : "Hard"}',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ))
                .toList(),
          ),
          IconButton(
            icon: const Icon(Icons.shuffle),
            onPressed: () {
              sfx.play(GameSound.tap);
              context.read<PuzzleLogic>().shuffle();
            },
          ),
        ],
      ),
      body: ConfettiBurst(
        trigger: _showConfetti,
        child: Column(
          children: [
            // Stats
            Container(
              padding:
                  const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                    colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)]),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _Stat(icon: Icons.touch_app,
                      label: 'Moves',
                      value: '${logic.moves}'),
                  _Stat(icon: Icons.timer,
                      label: 'Time',
                      value: logic.elapsed),
                  _Stat(
                    icon: Icons.check_circle_outline,
                    label: 'Correct',
                    value: '${logic.correctCount}/${n * n - 1}',
                  ),
                ],
              ),
            ),

            // Win banner
            if (logic.isWon)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                color: Colors.green[700],
                child: Column(
                  children: [
                    Text(
                      '🎉 Solved in ${logic.moves} moves!',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton.icon(
                      onPressed: () {
                        sfx.play(GameSound.tap);
                        context.read<PuzzleLogic>().shuffle();
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('New Game'),
                    ),
                  ],
                ),
              ),

            // Shuffling indicator
            if (logic.isShuffling)
              LinearProgressIndicator(
                backgroundColor: Colors.green[900],
                valueColor: const AlwaysStoppedAnimation(Colors.greenAccent),
              ),

            // Board
            Expanded(
              child: Center(
                child: SizedBox(
                  width: boardSize,
                  height: boardSize,
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: n,
                        mainAxisSpacing: 5,
                        crossAxisSpacing: 5,
                      ),
                      itemCount: n * n,
                      itemBuilder: (_, idx) {
                        final val = logic.tiles[idx];
                        final isBlank = val == n * n - 1;
                        final isCorrect = logic.isCorrect(idx);
                        final canMove =
                            logic._neighbors(logic.blank).contains(idx);

                        return GestureDetector(
                          onTap: () {
                            if (canMove) sfx.play(GameSound.slide);
                            logic.tap(idx);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 120),
                            curve: Curves.easeOut,
                            decoration: BoxDecoration(
                              color: isBlank
                                  ? Colors.transparent
                                  : isCorrect
                                      ? const Color(0xFF2E7D32)
                                      : const Color(0xFF1B5E20),
                              borderRadius: BorderRadius.circular(
                                  n <= 4 ? 12 : 8),
                              border: canMove && !isBlank
                                  ? Border.all(
                                      color: Colors.greenAccent,
                                      width: 2)
                                  : Border.all(
                                      color: Colors.green.withOpacity(0.2),
                                      width: 1),
                              boxShadow: isBlank
                                  ? null
                                  : [
                                      BoxShadow(
                                          color: (isCorrect
                                                  ? Colors.greenAccent
                                                  : Colors.green)
                                              .withOpacity(0.3),
                                          blurRadius: 6,
                                          offset: const Offset(0, 3))
                                    ],
                            ),
                            alignment: Alignment.center,
                            child: isBlank
                                ? null
                                : Column(
                                    mainAxisAlignment:
                                        MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        '${val + 1}',
                                        style: TextStyle(
                                          fontSize: boardSize /
                                              (n * 2.5),
                                          fontWeight: FontWeight.bold,
                                          color: isCorrect
                                              ? Colors.greenAccent
                                              : Colors.white,
                                        ),
                                      ),
                                      if (isCorrect)
                                        Icon(Icons.check,
                                            size: 10,
                                            color: Colors.greenAccent),
                                    ],
                                  ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Text(
                'Tap a tile next to the blank to move it',
                style: TextStyle(
                    color: Colors.green[700], fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final IconData icon;
  final String label, value;
  const _Stat(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: Colors.white70, size: 16),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style:
                    const TextStyle(color: Colors.white54, fontSize: 10)),
            Text(value,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
          ],
        ),
      ],
    );
  }
}
