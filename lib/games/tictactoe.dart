import 'package:flutter/material.dart';
import '../utils/effects.dart';
import '../utils/sound_manager.dart';

class TicTacToeGame extends StatefulWidget {
  final bool vsAI;
  const TicTacToeGame({super.key, required this.vsAI});

  @override
  State<TicTacToeGame> createState() => _TicTacToeGameState();
}

class _TicTacToeGameState extends State<TicTacToeGame>
    with TickerProviderStateMixin {
  List<String> board = List.filled(9, '');
  String current = 'X';
  String? winner;
  List<int> winLine = [];
  bool aiThinking = false;
  int xWins = 0, oWins = 0, draws = 0;
  bool confetti = false;

  late final List<AnimationController> _cellCtrl =
      List.generate(9, (i) => AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 250)));

  static const List<List<int>> winConditions = [
    [0,1,2],[3,4,5],[6,7,8],
    [0,3,6],[1,4,7],[2,5,8],
    [0,4,8],[2,4,6],
  ];

  @override
  void dispose() {
    for (final c in _cellCtrl) c.dispose();
    super.dispose();
  }

  void _tap(int i) {
    if (board[i].isNotEmpty || winner != null || aiThinking) return;
    if (widget.vsAI && current == 'O') return;
    _place(i);
  }

  void _place(int i) {
    setState(() {
      board[i] = current;
      _cellCtrl[i]
        ..reset()
        ..forward();
    });
    sfx.play(GameSound.tap);
    _check();
  }

  void _check() {
    final result = _evaluate(board);
    if (result != null) {
      setState(() {
        winner = result['player'] as String;
        winLine = (result['line'] as List).cast<int>();
        if (winner == 'X') xWins++;
        else if (winner == 'O') oWins++;
        else draws++;
        if (winner != 'Draw') {
          confetti = true;
          sfx.play(GameSound.win);
        } else {
          sfx.play(GameSound.lose);
        }
      });
      Future.delayed(const Duration(milliseconds: 100),
          () => setState(() => confetti = false));
      return;
    }
    current = current == 'X' ? 'O' : 'X';
    if (widget.vsAI && current == 'O' && winner == null) {
      setState(() => aiThinking = true);
      Future.delayed(const Duration(milliseconds: 450), () {
        if (!mounted) return;
        final move = _bestMove(List.from(board));
        if (move >= 0) _place(move);
        setState(() => aiThinking = false);
      });
    }
  }

  Map<String, dynamic>? _evaluate(List<String> b) {
    for (final line in winConditions) {
      if (b[line[0]].isNotEmpty &&
          b[line[0]] == b[line[1]] &&
          b[line[1]] == b[line[2]]) {
        return {'player': b[line[0]], 'line': line};
      }
    }
    if (!b.contains('')) return {'player': 'Draw', 'line': []};
    return null;
  }

  int _bestMove(List<String> b) {
    int best = -1000, bestI = -1;
    for (int i = 0; i < 9; i++) {
      if (b[i].isEmpty) {
        b[i] = 'O';
        final s = _minimax(b, false);
        b[i] = '';
        if (s > best) { best = s; bestI = i; }
      }
    }
    return bestI;
  }

  int _minimax(List<String> b, bool max) {
    final r = _evaluate(b);
    if (r != null) {
      final p = r['player'] as String;
      return p == 'O' ? 10 : p == 'X' ? -10 : 0;
    }
    int best = max ? -1000 : 1000;
    for (int i = 0; i < 9; i++) {
      if (b[i].isEmpty) {
        b[i] = max ? 'O' : 'X';
        final s = _minimax(b, !max);
        b[i] = '';
        if (max && s > best) best = s;
        if (!max && s < best) best = s;
      }
    }
    return best;
  }

  void _reset() {
    setState(() {
      board = List.filled(9, '');
      current = 'X';
      winner = null;
      winLine = [];
      aiThinking = false;
    });
  }

  Color get _bg => widget.vsAI
      ? const Color(0xFF1A0A0A)
      : const Color(0xFF0A0A1A);

  @override
  Widget build(BuildContext context) {
    final isX = current == 'X';
    final playerColor = isX ? const Color(0xFF42A5F5) : Colors.orange;
    final accentColor =
        widget.vsAI ? const Color(0xFFE53935) : const Color(0xFF1565C0);

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: accentColor,
        foregroundColor: Colors.white,
        title: Text(widget.vsAI ? '🤖 vs AI' : '👥 Two Players'),
        actions: [
          IconButton(
              icon: const Icon(Icons.refresh), onPressed: _reset),
        ],
      ),
      body: ConfettiBurst(
        trigger: confetti,
        child: Column(
          children: [
            // Score bar
            Container(
              width: double.infinity,
              padding:
                  const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                    colors: [accentColor, accentColor.withOpacity(0.7)]),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _Score(
                      label: widget.vsAI ? 'You (X)' : 'X',
                      val: xWins,
                      color: Colors.blue[100]!),
                  _Score(label: 'Draw', val: draws, color: Colors.white),
                  _Score(
                      label: widget.vsAI ? 'AI (O)' : 'O',
                      val: oWins,
                      color: Colors.orange[100]!),
                ],
              ),
            ),

            // Status
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: winner == null
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (aiThinking) ...[
                          const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white54),
                          ),
                          const SizedBox(width: 10),
                        ],
                        Text(
                          aiThinking
                              ? 'AI is thinking...'
                              : widget.vsAI
                                  ? (current == 'X'
                                      ? 'Your turn ✊'
                                      : 'AI\'s turn...')
                                  : 'Player $current\'s turn',
                          style: TextStyle(
                              color: playerColor,
                              fontSize: 18,
                              fontWeight: FontWeight.bold),
                        ),
                      ],
                    )
                  : AnimatedOpacity(
                      opacity: 1,
                      duration: const Duration(milliseconds: 300),
                      child: Text(
                        winner == 'Draw'
                            ? '🤝 It\'s a Draw!'
                            : winner == 'X' && widget.vsAI
                                ? '🎉 You win!'
                                : winner == 'O' && widget.vsAI
                                    ? '🤖 AI wins!'
                                    : '🎉 Player $winner wins!',
                        style: const TextStyle(
                            color: Colors.amber,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            shadows: [
                              Shadow(
                                  blurRadius: 12,
                                  color: Colors.amber)
                            ]),
                      ),
                    ),
            ),

            // Board
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                      ),
                      itemCount: 9,
                      itemBuilder: (_, idx) {
                        final isWin = winLine.contains(idx);
                        final cell = board[idx];
                        return TapScale(
                          onTap: () => _tap(idx),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            decoration: BoxDecoration(
                              color: isWin
                                  ? Colors.amber.withOpacity(0.25)
                                  : Colors.white.withOpacity(0.06),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isWin
                                    ? Colors.amber
                                    : Colors.white.withOpacity(0.1),
                                width: isWin ? 2 : 1,
                              ),
                              boxShadow: isWin
                                  ? [
                                      BoxShadow(
                                          color: Colors.amber.withOpacity(0.4),
                                          blurRadius: 12)
                                    ]
                                  : null,
                            ),
                            alignment: Alignment.center,
                            child: cell.isEmpty
                                ? null
                                : ScaleTransition(
                                    scale: CurvedAnimation(
                                        parent: _cellCtrl[idx],
                                        curve: Curves.elasticOut),
                                    child: Text(
                                      cell,
                                      style: TextStyle(
                                        fontSize: 52,
                                        fontWeight: FontWeight.bold,
                                        color: cell == 'X'
                                            ? const Color(0xFF42A5F5)
                                            : Colors.orange,
                                        shadows: [
                                          Shadow(
                                            blurRadius: 16,
                                            color: (cell == 'X'
                                                    ? const Color(0xFF42A5F5)
                                                    : Colors.orange)
                                                .withOpacity(0.6),
                                          )
                                        ],
                                      ),
                                    ),
                                  ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),

            if (winner != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 30),
                child: ElevatedButton.icon(
                  onPressed: _reset,
                  icon: const Icon(Icons.replay),
                  label: const Text('Play Again',
                      style: TextStyle(fontSize: 16)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 36, vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    shadowColor: accentColor.withOpacity(0.5),
                    elevation: 8,
                  ),
                ),
              )
            else
              const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}

class _Score extends StatelessWidget {
  final String label;
  final int val;
  final Color color;
  const _Score({required this.label, required this.val, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 90,
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3))),
      child: Column(
        children: [
          Text(label,
              style: TextStyle(
                  color: color, fontSize: 11, fontWeight: FontWeight.bold)),
          const SizedBox(height: 3),
          Text('$val',
              style: TextStyle(
                  color: color,
                  fontSize: 28,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
