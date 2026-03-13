import 'dart:math';
import 'package:flutter/material.dart';

// ─── Confetti Burst ────────────────────────────────────────────────
class ConfettiBurst extends StatefulWidget {
  final Widget child;
  final bool trigger;
  const ConfettiBurst({super.key, required this.child, required this.trigger});

  @override
  State<ConfettiBurst> createState() => _ConfettiBurstState();
}

class _ConfettiBurstState extends State<ConfettiBurst>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  final List<_Particle> _particles = [];
  final Random _rng = Random();

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200))
      ..addListener(() => setState(() {}))
      ..addStatusListener((s) {
        if (s == AnimationStatus.completed) _particles.clear();
      });
  }

  @override
  void didUpdateWidget(ConfettiBurst old) {
    super.didUpdateWidget(old);
    if (widget.trigger && !old.trigger) _burst();
  }

  void _burst() {
    _particles.clear();
    for (int i = 0; i < 60; i++) {
      _particles.add(_Particle(
        angle: _rng.nextDouble() * 2 * pi,
        speed: 80 + _rng.nextDouble() * 200,
        color: Colors.primaries[_rng.nextInt(Colors.primaries.length)],
        size: 4 + _rng.nextDouble() * 8,
      ));
    }
    _ctrl
      ..reset()
      ..forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        widget.child,
        if (_particles.isNotEmpty)
          Positioned.fill(
            child: CustomPaint(
              painter: _ParticlePainter(_particles, _ctrl.value),
            ),
          ),
      ],
    );
  }
}

class _Particle {
  final double angle, speed, size;
  final Color color;
  _Particle(
      {required this.angle,
      required this.speed,
      required this.color,
      required this.size});
}

class _ParticlePainter extends CustomPainter {
  final List<_Particle> particles;
  final double progress;
  _ParticlePainter(this.particles, this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2, cy = size.height / 2;
    for (final p in particles) {
      final dist = p.speed * progress;
      final x = cx + cos(p.angle) * dist;
      final y = cy + sin(p.angle) * dist - 100 * progress * progress;
      final alpha = (1.0 - progress).clamp(0.0, 1.0);
      final paint = Paint()
        ..color = p.color.withOpacity(alpha)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(x, y), p.size * (1 - progress * 0.5), paint);
    }
  }

  @override
  bool shouldRepaint(_ParticlePainter old) => true;
}

// ─── Pulsing Glow Border ───────────────────────────────────────────
class PulseGlow extends StatefulWidget {
  final Widget child;
  final Color color;
  final bool active;
  const PulseGlow(
      {super.key,
      required this.child,
      this.color = Colors.amber,
      this.active = true});

  @override
  State<PulseGlow> createState() => _PulseGlowState();
}

class _PulseGlowState extends State<PulseGlow>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900))
      ..repeat(reverse: true);
    _anim = Tween<double>(begin: 0, end: 14).animate(
        CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.active) return widget.child;
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, child) => Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: widget.color.withOpacity(0.6),
                blurRadius: _anim.value,
                spreadRadius: _anim.value * 0.4),
          ],
        ),
        child: child,
      ),
      child: widget.child,
    );
  }
}

// ─── Animated scale tap ───────────────────────────────────────────
class TapScale extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  const TapScale({super.key, required this.child, required this.onTap});

  @override
  State<TapScale> createState() => _TapScaleState();
}

class _TapScaleState extends State<TapScale>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 100),
        lowerBound: 0.92,
        upperBound: 1.0,
        value: 1.0);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _ctrl.reverse(),
      onTapUp: (_) {
        _ctrl.forward();
        widget.onTap();
      },
      onTapCancel: () => _ctrl.forward(),
      child: ScaleTransition(scale: _ctrl, child: widget.child),
    );
  }
}

// ─── Floating Score Pop ───────────────────────────────────────────
class ScorePop extends StatefulWidget {
  final String text;
  final Color color;
  const ScorePop({super.key, required this.text, required this.color});

  @override
  State<ScorePop> createState() => _ScorePopState();
}

class _ScorePopState extends State<ScorePop>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale, _opacity, _offset;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    _scale = Tween<double>(begin: 0.5, end: 1.4)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut));
    _opacity = Tween<double>(begin: 1, end: 0)
        .animate(CurvedAnimation(
            parent: _ctrl,
            curve: const Interval(0.5, 1.0, curve: Curves.easeIn)));
    _offset = Tween<double>(begin: 0, end: -60)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Opacity(
        opacity: _opacity.value,
        child: Transform.translate(
          offset: Offset(0, _offset.value),
          child: Transform.scale(
            scale: _scale.value,
            child: Text(
              widget.text,
              style: TextStyle(
                  color: widget.color,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  shadows: const [Shadow(blurRadius: 6, color: Colors.black54)]),
            ),
          ),
        ),
      ),
    );
  }
}
