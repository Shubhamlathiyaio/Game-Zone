import 'package:flutter/material.dart';
import 'games/password_game.dart';
import 'games/tictactoe.dart';
import 'games/number_puzzle.dart';
import 'games/snake_game.dart';
import 'utils/effects.dart';
import 'utils/sound_manager.dart';

class GameZone extends StatefulWidget {
  const GameZone({super.key});
  @override
  State<GameZone> createState() => _GameZoneState();
}

class _GameZoneState extends State<GameZone>
    with SingleTickerProviderStateMixin {
  late AnimationController _bgCtrl;

  static const List<Map<String, dynamic>> _games = [
    {
      'title': 'Password\nGame',
      'emoji': '🔐',
      'subtitle': 'Crack the code!',
      'colors': [Color(0xFF6A1B9A), Color(0xFFAB47BC)],
      'shadow': Color(0xFF6A1B9A),
    },
    {
      'title': 'Tic Tac\nToe',
      'emoji': '⭕',
      'subtitle': '2P or vs AI',
      'colors': [Color(0xFF0D47A1), Color(0xFF42A5F5)],
      'shadow': Color(0xFF0D47A1),
    },
    {
      'title': 'Number\nPuzzle',
      'emoji': '🔢',
      'subtitle': 'Any grid size!',
      'colors': [Color(0xFF1B5E20), Color(0xFF66BB6A)],
      'shadow': Color(0xFF1B5E20),
    },
    {
      'title': 'Snake\nGame',
      'emoji': '🐍',
      'subtitle': 'Wall or wrap?',
      'colors': [Color(0xFFE65100), Color(0xFFFFCA28)],
      'shadow': Color(0xFFE65100),
    },
  ];

  @override
  void initState() {
    super.initState();
    _bgCtrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 6))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _bgCtrl.dispose();
    super.dispose();
  }

  void _open(BuildContext context, int index) {
    sfx.play(GameSound.tap);
    switch (_games[index]['title'] as String) {
      case 'Password\nGame':
        Navigator.push(context, _route(const PasswordGame()));
        break;
      case 'Tic Tac\nToe':
        _showTicTacToeDialog(context);
        break;
      case 'Number\nPuzzle':
        _showPuzzleDialog(context);
        break;
      case 'Snake\nGame':
        _showSnakeDialog(context);
        break;
    }
  }

  void _showTicTacToeDialog(BuildContext ctx) {
    showDialog(
      context: ctx,
      builder: (_) => _ModeDialog(
        title: 'Tic Tac Toe',
        emoji: '⭕',
        options: const [
          _ModeOption('👥 Two Players', '2 friends on same device',
              Color(0xFF0D47A1)),
          _ModeOption(
              '🤖 vs AI', 'Beat the unbeatable bot', Color(0xFF1565C0)),
        ],
        onSelect: (i) {
          Navigator.pop(ctx);
          Navigator.push(ctx, _route(TicTacToeGame(vsAI: i == 1)));
        },
      ),
    );
  }

  void _showPuzzleDialog(BuildContext ctx) {
    showDialog(
      context: ctx,
      builder: (_) => _GridSizeDialog(
        onSelect: (n) {
          Navigator.pop(ctx);
          Navigator.push(ctx, _route(NumberPuzzleGame(initialSize: n)));
        },
      ),
    );
  }

  void _showSnakeDialog(BuildContext ctx) {
    showDialog(
      context: ctx,
      builder: (_) => _ModeDialog(
        title: 'Snake Game',
        emoji: '🐍',
        options: const [
          _ModeOption('🌀 Wrap-Around',
              'Snake goes through walls', Color(0xFFE65100)),
          _ModeOption(
              '💥 Wall Crash', 'Hit the wall = game over', Color(0xFFBF360C)),
        ],
        onSelect: (i) {
          Navigator.pop(ctx);
          Navigator.push(ctx, _route(SnakeGame(wrapAround: i == 0)));
        },
      ),
    );
  }

  PageRouteBuilder _route(Widget page) => PageRouteBuilder(
        pageBuilder: (_, anim, __) => page,
        transitionsBuilder: (_, anim, __, child) => SlideTransition(
          position: Tween<Offset>(
                  begin: const Offset(0, 1), end: Offset.zero)
              .animate(
                  CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
          child: child,
        ),
        transitionDuration: const Duration(milliseconds: 350),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _bgCtrl,
        builder: (_, child) => Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.lerp(const Color(0xFF0D0D2B), const Color(0xFF1A003A),
                    _bgCtrl.value)!,
                Color.lerp(const Color(0xFF1A003A), const Color(0xFF0D0D2B),
                    _bgCtrl.value)!,
              ],
            ),
          ),
          child: child,
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 8),
                child: Column(
                  children: [
                    ShaderMask(
                      shaderCallback: (b) => const LinearGradient(
                        colors: [
                          Color(0xFFFFD700),
                          Color(0xFFFF6B6B),
                          Color(0xFF4ECDC4)
                        ],
                      ).createShader(b),
                      child: const Text(
                        '🎮 GAME ZONE',
                        style: TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: 3,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Choose your game',
                      style: TextStyle(
                          color: Colors.white.withOpacity(0.5),
                          fontSize: 14,
                          letterSpacing: 1.5),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: 0.88,
                    ),
                    itemCount: _games.length,
                    itemBuilder: (context, i) => _GameCard(
                      game: _games[i],
                      onTap: () => _open(context, i),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: StatefulBuilder(
                  builder: (_, ss) => GestureDetector(
                    onTap: () => ss(() => sfx.muted = !sfx.muted),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: Colors.white.withOpacity(0.12)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            sfx.muted ? Icons.volume_off : Icons.volume_up,
                            color: Colors.white70,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            sfx.muted ? 'Sound Off' : 'Sound On',
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Game card with shine sweep ───────────────────────────────────
class _GameCard extends StatefulWidget {
  final Map<String, dynamic> game;
  final VoidCallback onTap;
  const _GameCard({required this.game, required this.onTap});

  @override
  State<_GameCard> createState() => _GameCardState();
}

class _GameCardState extends State<_GameCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _shine;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 3))
      ..repeat(reverse: true);
    _shine = Tween<double>(begin: -1.5, end: 2.5)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = widget.game['colors'] as List<Color>;
    final shadow = widget.game['shadow'] as Color;

    return TapScale(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _shine,
        builder: (_, child) => Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
                colors: colors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                  color: shadow.withOpacity(0.5),
                  blurRadius: 16,
                  offset: const Offset(0, 8))
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Stack(
              children: [
                Positioned.fill(
                  child: Transform(
                    transform: Matrix4.skewX(-0.3)
                      ..translate(_shine.value * 200),
                    child: Container(
                      width: 60,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [
                          Colors.white.withOpacity(0),
                          Colors.white.withOpacity(0.07),
                          Colors.white.withOpacity(0),
                        ]),
                      ),
                    ),
                  ),
                ),
                if (child != null) child,
              ],
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(widget.game['emoji'] as String,
                  style: const TextStyle(fontSize: 52)),
              const SizedBox(height: 12),
              Text(
                widget.game['title'] as String,
                style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    height: 1.2),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                widget.game['subtitle'] as String,
                style: TextStyle(
                    fontSize: 11,
                    color: Colors.white.withOpacity(0.75)),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Mode dialog ───────────────────────────────────────────────────
class _ModeOption {
  final String title, subtitle;
  final Color color;
  const _ModeOption(this.title, this.subtitle, this.color);
}

class _ModeDialog extends StatelessWidget {
  final String title, emoji;
  final List<_ModeOption> options;
  final void Function(int) onSelect;
  const _ModeDialog(
      {required this.title,
      required this.emoji,
      required this.options,
      required this.onSelect});

  @override
  Widget build(BuildContext ctx) {
    return Dialog(
      backgroundColor: const Color(0xFF1A1A2E),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 48)),
            const SizedBox(height: 8),
            Text(title,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('Choose mode',
                style: TextStyle(
                    color: Colors.white.withOpacity(0.5), fontSize: 13)),
            const SizedBox(height: 20),
            ...options.asMap().entries.map((e) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TapScale(
                    onTap: () => onSelect(e.key),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 14),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [
                          e.value.color,
                          e.value.color.withOpacity(0.7)
                        ]),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                              color: e.value.color.withOpacity(0.35),
                              blurRadius: 8,
                              offset: const Offset(0, 4))
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(e.value.title,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold)),
                          const SizedBox(height: 2),
                          Text(e.value.subtitle,
                              style: TextStyle(
                                  color: Colors.white.withOpacity(0.75),
                                  fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
                )),
          ],
        ),
      ),
    );
  }
}

// ─── Grid size picker ─────────────────────────────────────────────
class _GridSizeDialog extends StatelessWidget {
  final void Function(int) onSelect;
  const _GridSizeDialog({required this.onSelect});

  @override
  Widget build(BuildContext ctx) {
    const sizes = [3, 4, 5, 6, 7, 8];
    const colors = [
      Color(0xFF1B5E20), Color(0xFF2E7D32), Color(0xFF388E3C),
      Color(0xFF43A047), Color(0xFF4CAF50), Color(0xFF66BB6A),
    ];
    return Dialog(
      backgroundColor: const Color(0xFF1A1A2E),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🔢', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 8),
            const Text('Number Puzzle',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('Pick a grid size',
                style: TextStyle(
                    color: Colors.white.withOpacity(0.5), fontSize: 13)),
            const SizedBox(height: 20),
            GridView.count(
              shrinkWrap: true,
              crossAxisCount: 3,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.4,
              children: sizes.asMap().entries.map((e) {
                final n = sizes[e.key];
                return TapScale(
                  onTap: () => onSelect(n),
                  child: Container(
                    decoration: BoxDecoration(
                      color: colors[e.key],
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                            color: colors[e.key].withOpacity(0.4),
                            blurRadius: 6)
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('${n}×$n',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold)),
                        Text(
                            n <= 3
                                ? 'Easy'
                                : n <= 5
                                    ? 'Medium'
                                    : 'Hard',
                            style: TextStyle(
                                color: Colors.white.withOpacity(0.7),
                                fontSize: 10)),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
