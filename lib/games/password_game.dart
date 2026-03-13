import 'package:flutter/material.dart';
import '../utils/effects.dart';
import '../utils/sound_manager.dart';

class PasswordGame extends StatefulWidget {
  const PasswordGame({super.key});

  @override
  State<PasswordGame> createState() => _PasswordGameState();
}

class _PasswordGameState extends State<PasswordGame>
    with TickerProviderStateMixin {
  static const int codeLen = 4;
  static const int maxTries = 8;

  late List<int> secret;
  final List<List<int>> guesses = [];
  final List<Map<String, int>> feedback = [];
  List<int> current = List.filled(codeLen, -1);
  bool gameOver = false, won = false;
  bool _confetti = false;

  late List<AnimationController> _digitCtrl;

  @override
  void initState() {
    super.initState();
    _digitCtrl = List.generate(
        codeLen,
        (_) => AnimationController(
            vsync: this, duration: const Duration(milliseconds: 200)));
    _newGame();
  }

  @override
  void dispose() {
    for (final c in _digitCtrl) c.dispose();
    super.dispose();
  }

  void _newGame() {
    final nums = List.generate(10, (i) => i)..shuffle();
    secret = nums.sublist(0, codeLen);
    guesses.clear();
    feedback.clear();
    current = List.filled(codeLen, -1);
    gameOver = false;
    won = false;
  }

  void _adjust(int pos, int delta) {
    if (gameOver) return;
    int v = current[pos];
    v = v == -1 ? (delta > 0 ? 0 : 9) : (v + delta + 10) % 10;
    current[pos] = v;
    _digitCtrl[pos]
      ..reset()
      ..forward();
    sfx.play(GameSound.tap);
  }

  void _submit() {
    if (current.contains(-1)) return;
    sfx.play(GameSound.submit);
    final guess = List<int>.from(current);
    final sc = List<int>.from(secret);
    final gc = List<int>.from(guess);
    int exact = 0, partial = 0;
    for (int i = 0; i < codeLen; i++) {
      if (gc[i] == sc[i]) { exact++; sc[i] = -1; gc[i] = -2; }
    }
    for (int i = 0; i < codeLen; i++) {
      if (gc[i] >= 0 && sc.contains(gc[i])) {
        partial++;
        sc[sc.indexOf(gc[i])] = -1;
      }
    }
    guesses.add(guess);
    feedback.add({'exact': exact, 'partial': partial});
    if (exact == codeLen) {
      won = true;
      gameOver = true;
      sfx.play(GameSound.win);
      setState(() => _confetti = true);
      Future.delayed(const Duration(milliseconds: 100),
          () => setState(() => _confetti = false));
    } else if (guesses.length >= maxTries) {
      gameOver = true;
      sfx.play(GameSound.lose);
    }
    current = List.filled(codeLen, -1);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D001A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF6A1B9A),
        foregroundColor: Colors.white,
        title: const Text('🔐 Password Game'),
        actions: [
          IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () => setState(_newGame)),
        ],
      ),
      body: ConfettiBurst(
        trigger: _confetti,
        child: Column(
          children: [
            // Info bar
            Container(
              padding:
                  const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                    colors: [Color(0xFF6A1B9A), Color(0xFF4A0072)]),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Try: ${guesses.length}/$maxTries',
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold)),
                  Row(
                    children: const [
                      Text('✅ Right place',
                          style: TextStyle(color: Colors.white70, fontSize: 12)),
                      SizedBox(width: 10),
                      Text('❓ Wrong place',
                          style: TextStyle(color: Colors.white70, fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ),

            // Guess list
            Expanded(
              child: guesses.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('🔐',
                              style: TextStyle(fontSize: 64)),
                          const SizedBox(height: 12),
                          Text(
                            'Guess the $codeLen-digit code!',
                            style: TextStyle(
                                color: Colors.purple[200], fontSize: 16),
                          ),
                          Text(
                            'All digits are unique (0–9)',
                            style: TextStyle(
                                color: Colors.purple[300], fontSize: 13),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: guesses.length,
                      reverse: false,
                      itemBuilder: (_, i) {
                        final g = guesses[i];
                        final f = feedback[i];
                        final isLast = i == guesses.length - 1;
                        return TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: 1),
                          duration: const Duration(milliseconds: 300),
                          builder: (_, v, child) => Opacity(
                            opacity: v,
                            child: Transform.translate(
                              offset: Offset(0, (1 - v) * 20),
                              child: child,
                            ),
                          ),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 12),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.06),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isLast && !gameOver
                                    ? const Color(0xFF6A1B9A)
                                    : Colors.white.withOpacity(0.08),
                                width: isLast && !gameOver ? 2 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 24,
                                  child: Text('${i + 1}',
                                      style: TextStyle(
                                          color: Colors.white.withOpacity(0.3),
                                          fontSize: 12)),
                                ),
                                ...g.map((d) => Container(
                                      width: 38,
                                      height: 38,
                                      margin: const EdgeInsets.symmetric(
                                          horizontal: 3),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF6A1B9A),
                                        borderRadius:
                                            BorderRadius.circular(8),
                                        boxShadow: [
                                          BoxShadow(
                                              color: const Color(0xFF6A1B9A)
                                                  .withOpacity(0.4),
                                              blurRadius: 6)
                                        ],
                                      ),
                                      alignment: Alignment.center,
                                      child: Text('$d',
                                          style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 18)),
                                    )),
                                const Spacer(),
                                Wrap(
                                  spacing: 2,
                                  children: [
                                    ...List.generate(
                                        f['exact']!, (_) => const Text('✅')),
                                    ...List.generate(
                                        f['partial']!, (_) => const Text('❓')),
                                    if (f['exact'] == 0 && f['partial'] == 0)
                                      const Text('❌',
                                          style: TextStyle(fontSize: 16)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),

            // Game over
            if (gameOver)
              PulseGlow(
                color: won ? Colors.green : Colors.red,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                      vertical: 16, horizontal: 20),
                  color:
                      won ? Colors.green[800] : Colors.red[900],
                  child: Column(
                    children: [
                      Text(
                        won
                            ? '🎉 Cracked in ${guesses.length} tries!'
                            : '💀 Game Over!',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold),
                      ),
                      if (!won) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Code: ${secret.join('  ')}',
                          style: const TextStyle(
                              color: Colors.white, fontSize: 18),
                        ),
                      ],
                      const SizedBox(height: 10),
                      ElevatedButton.icon(
                        onPressed: () => setState(_newGame),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Play Again'),
                      ),
                    ],
                  ),
                ),
              ),

            // Input row
            if (!gameOver)
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.04),
                  border: Border(
                      top: BorderSide(
                          color: Colors.white.withOpacity(0.1))),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(
                        codeLen,
                        (i) => _DigitPicker(
                          digit: current[i],
                          ctrl: _digitCtrl[i],
                          onUp: () => setState(() => _adjust(i, 1)),
                          onDown: () => setState(() => _adjust(i, -1)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: current.contains(-1) ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6A1B9A),
                          foregroundColor: Colors.white,
                          disabledBackgroundColor:
                              Colors.white.withOpacity(0.08),
                          padding:
                              const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          elevation: 6,
                          shadowColor:
                              const Color(0xFF6A1B9A).withOpacity(0.5),
                        ),
                        child: Text(
                          current.contains(-1)
                              ? 'Set all digits first'
                              : 'Submit Guess',
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DigitPicker extends StatelessWidget {
  final int digit;
  final AnimationController ctrl;
  final VoidCallback onUp, onDown;
  const _DigitPicker(
      {required this.digit,
      required this.ctrl,
      required this.onUp,
      required this.onDown});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TapScale(
          onTap: onUp,
          child: Container(
            padding: const EdgeInsets.all(8),
            child: const Icon(Icons.keyboard_arrow_up,
                color: Color(0xFFAB47BC), size: 28),
          ),
        ),
        ScaleTransition(
          scale: Tween<double>(begin: 0.7, end: 1.0).animate(
              CurvedAnimation(parent: ctrl, curve: Curves.elasticOut)),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: digit == -1
                  ? Colors.white.withOpacity(0.05)
                  : const Color(0xFF6A1B9A),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: digit == -1
                    ? Colors.white.withOpacity(0.1)
                    : const Color(0xFFAB47BC),
                width: 1.5,
              ),
              boxShadow: digit != -1
                  ? [
                      BoxShadow(
                          color:
                              const Color(0xFF6A1B9A).withOpacity(0.5),
                          blurRadius: 10,
                          offset: const Offset(0, 4))
                    ]
                  : null,
            ),
            alignment: Alignment.center,
            child: Text(
              digit == -1 ? '?' : '$digit',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: digit == -1
                    ? Colors.white.withOpacity(0.2)
                    : Colors.white,
              ),
            ),
          ),
        ),
        TapScale(
          onTap: onDown,
          child: Container(
            padding: const EdgeInsets.all(8),
            child: const Icon(Icons.keyboard_arrow_down,
                color: Color(0xFFAB47BC), size: 28),
          ),
        ),
      ],
    );
  }
}
