import 'package:flutter/material.dart';

class AiTicTacToe extends StatefulWidget {
  const AiTicTacToe({super.key});

  @override
  State<AiTicTacToe> createState() => _AiTicTacToeState();
}

class _AiTicTacToeState extends State<AiTicTacToe> {
  List<String> board = List.filled(9, '');
  bool playerTurn = true; // X = human, O = AI
  String? winner;
  List<int> winLine = [];
  bool aiThinking = false;
  int playerWins = 0, aiWins = 0, draws = 0;

  static const List<List<int>> winConditions = [
    [0, 1, 2], [3, 4, 5], [6, 7, 8],
    [0, 3, 6], [1, 4, 7], [2, 5, 8],
    [0, 4, 8], [2, 4, 6],
  ];

  void _tap(int index) {
    if (!playerTurn || board[index].isNotEmpty || winner != null || aiThinking) {
      return;
    }
    setState(() {
      board[index] = 'X';
      final result = _evaluate(board);
      if (result != null) {
        _endGame(result);
        return;
      }
      playerTurn = false;
      aiThinking = true;
    });

    // AI move after a short delay
    Future.delayed(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      final move = _getBestMove(List.from(board));
      setState(() {
        if (move >= 0) board[move] = 'O';
        aiThinking = false;
        final result = _evaluate(board);
        if (result != null) {
          _endGame(result);
        } else {
          playerTurn = true;
        }
      });
    });
  }

  void _endGame(Map<String, dynamic> result) {
    winner = result['player'] as String;
    winLine = (result['line'] as List).cast<int>();
    if (winner == 'X') playerWins++;
    else if (winner == 'O') aiWins++;
    else draws++;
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

  int _getBestMove(List<String> b) {
    int bestScore = -1000;
    int bestMove = -1;
    for (int i = 0; i < 9; i++) {
      if (b[i].isEmpty) {
        b[i] = 'O';
        final score = _minimax(b, false);
        b[i] = '';
        if (score > bestScore) {
          bestScore = score;
          bestMove = i;
        }
      }
    }
    return bestMove;
  }

  int _minimax(List<String> b, bool isMaximizing) {
    final result = _evaluate(b);
    if (result != null) {
      final p = result['player'] as String;
      if (p == 'O') return 10;
      if (p == 'X') return -10;
      return 0;
    }
    if (isMaximizing) {
      int best = -1000;
      for (int i = 0; i < 9; i++) {
        if (b[i].isEmpty) {
          b[i] = 'O';
          final score = _minimax(b, false);
          b[i] = '';
          if (score > best) best = score;
        }
      }
      return best;
    } else {
      int best = 1000;
      for (int i = 0; i < 9; i++) {
        if (b[i].isEmpty) {
          b[i] = 'X';
          final score = _minimax(b, true);
          b[i] = '';
          if (score < best) best = score;
        }
      }
      return best;
    }
  }

  void _reset() {
    setState(() {
      board = List.filled(9, '');
      playerTurn = true;
      winner = null;
      winLine = [];
      aiThinking = false;
    });
  }

  String get _statusText {
    if (winner == 'Draw') return "It's a Draw! 🤝";
    if (winner == 'X') return 'You win! 🎉';
    if (winner == 'O') return 'AI wins! 🤖';
    if (aiThinking) return 'AI is thinking...';
    return 'Your turn (X)';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFEBEE),
      appBar: AppBar(
        title: const Text('AI Tic Tac Toe'),
        backgroundColor: const Color(0xFFB71C1C),
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _reset),
        ],
      ),
      body: Column(
        children: [
          // Scoreboard
          Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFB71C1C), Color(0xFFC62828)],
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _ScoreCard(label: 'You (X)', value: playerWins, color: Colors.blue[100]!),
                _ScoreCard(label: 'DRAW', value: draws, color: Colors.white),
                _ScoreCard(label: 'AI (O)', value: aiWins, color: Colors.red[100]!),
              ],
            ),
          ),

          // Status
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (aiThinking) ...[
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Color(0xFFB71C1C),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Text(
                  _statusText,
                  style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFB71C1C)),
                ),
              ],
            ),
          ),

          // Board
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Center(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                    ),
                    itemCount: 9,
                    itemBuilder: (context, index) {
                      final isWin = winLine.contains(index);
                      final cell = board[index];
                      return GestureDetector(
                        onTap: () => _tap(index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          decoration: BoxDecoration(
                            color: isWin
                                ? Colors.amber[300]
                                : Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                  color: Colors.red.withOpacity(0.15),
                                  blurRadius: 6,
                                  offset: const Offset(0, 3))
                            ],
                          ),
                          alignment: Alignment.center,
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            child: Text(
                              cell,
                              key: ValueKey('$index$cell'),
                              style: TextStyle(
                                fontSize: 56,
                                fontWeight: FontWeight.bold,
                                color: cell == 'X'
                                    ? const Color(0xFF1565C0)
                                    : const Color(0xFFB71C1C),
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

          // Play again
          if (winner != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 28),
              child: ElevatedButton.icon(
                onPressed: _reset,
                icon: const Icon(Icons.replay),
                label: const Text('Play Again',
                    style: TextStyle(fontSize: 16)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFB71C1C),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 36, vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            )
          else
            const SizedBox(height: 28),
        ],
      ),
    );
  }
}

class _ScoreCard extends StatelessWidget {
  final String label;
  final int value;
  final Color color;

  const _ScoreCard(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 90,
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
          color: color, borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87)),
          const SizedBox(height: 4),
          Text('$value',
              style: const TextStyle(
                  fontSize: 28, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
