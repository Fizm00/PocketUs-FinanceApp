import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ConfettiOverlay {
  static void show(BuildContext context, {Duration duration = const Duration(milliseconds: 3500)}) {
    final overlayState = Overlay.of(context);
    late OverlayEntry entry;

    entry = OverlayEntry(
      builder: (context) => _ConfettiScreen(
        duration: duration,
        onFinished: () {
          entry.remove();
        },
      ),
    );

    overlayState.insert(entry);
  }
}

class _ConfettiScreen extends StatefulWidget {
  final Duration duration;
  final VoidCallback onFinished;

  const _ConfettiScreen({
    required this.duration,
    required this.onFinished,
  });

  @override
  State<_ConfettiScreen> createState() => _ConfettiScreenState();
}

class _ConfettiScreenState extends State<_ConfettiScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<_Particle> _particles = [];
  final Random _random = Random();
  bool _fadingOut = false;
  double _opacity = 1.0;

  @override
  void initState() {
    super.initState();
    // Play a subtle success haptic warning/vibration
    HapticFeedback.successNotification();

    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    _controller.addListener(() {
      _updateParticles();
    });

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _fadeOutAndFinish();
      }
    });

    _controller.forward();
  }

  void _fadeOutAndFinish() async {
    if (_fadingOut) return;
    setState(() {
      _fadingOut = true;
    });

    // Fade out over 500ms
    for (int i = 0; i < 10; i++) {
      if (!mounted) break;
      await Future.delayed(const Duration(milliseconds: 50));
      setState(() {
        _opacity = (1.0 - (i / 10)).clamp(0.0, 1.0);
      });
    }

    widget.onFinished();
  }

  void _spawnParticles(Size size) {
    if (_particles.isNotEmpty) return;

    // Spawn 100 particles at the top of the screen (spread across the width)
    final colors = [
      const Color(0xFFC4F232), // Neon Lime
      const Color(0xFF818CF8), // Indigo
      const Color(0xFF10B981), // Emerald
      const Color(0xFFEC4899), // Pink
      const Color(0xFFF59E0B), // Gold/Amber
      const Color(0xFF3B82F6), // Blue
    ];

    for (int i = 0; i < 100; i++) {
      _particles.add(
        _Particle(
          x: _random.nextDouble() * size.width,
          y: -_random.nextDouble() * 100, // Starts off-screen
          vx: (_random.nextDouble() - 0.5) * 6, // Horizontal speed
          vy: _random.nextDouble() * 5 + 4,      // Vertical speed
          color: colors[_random.nextInt(colors.length)],
          angle: _random.nextDouble() * 2 * pi,
          rotationSpeed: (_random.nextDouble() - 0.5) * 0.3,
          shape: _random.nextBool() ? _ParticleShape.circle : _ParticleShape.rectangle,
          size: _random.nextDouble() * 8 + 6,
        ),
      );
    }
  }

  void _updateParticles() {
    if (!mounted) return;
    for (var p in _particles) {
      // Apply gravity
      p.vy += 0.15;
      // Apply air resistance / drag
      p.vx *= 0.98;
      p.vy *= 0.98;
      // Apply wind drift
      p.vx += sin(_controller.value * 2 * pi + p.x) * 0.05;

      // Move
      p.x += p.vx;
      p.y += p.vy;
      
      // Spin
      p.angle += p.rotationSpeed;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    _spawnParticles(size);

    return Material(
      color: Colors.transparent,
      child: IgnorePointer(
        child: Opacity(
          opacity: _opacity,
          child: Stack(
            children: [
              // 1. Particle Painter canvas wrapped in AnimatedBuilder to isolate repaints
              AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  return CustomPaint(
                    size: Size.infinite,
                    painter: _ConfettiPainter(particles: _particles),
                  );
                },
              ),
              // 2. Success Banner Overlay
              Center(
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0.0, end: 1.0),
                  duration: const Duration(milliseconds: 800),
                  curve: Curves.elasticOut,
                  builder: (context, val, child) {
                    return Transform.scale(
                      scale: val,
                      child: child,
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
                    decoration: BoxDecoration(
                      color: const Color(0xFF09090B).withOpacity(0.9),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: const Color(0xFFC4F232),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFC4F232).withOpacity(0.2),
                          blurRadius: 24,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                    child: const Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.stars_rounded,
                          color: Color(0xFFC4F232),
                          size: 48,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'TARGET TERCAPAI!',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Luar biasa! Celenganmu telah terisi penuh.',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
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

enum _ParticleShape { circle, rectangle }

class _Particle {
  double x;
  double y;
  double vx;
  double vy;
  final Color color;
  double angle;
  final double rotationSpeed;
  final _ParticleShape shape;
  final double size;

  _Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.color,
    required this.angle,
    required this.rotationSpeed,
    required this.shape,
    required this.size,
  });
}

class _ConfettiPainter extends CustomPainter {
  final List<_Particle> particles;

  _ConfettiPainter({required this.particles});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    for (var p in particles) {
      if (p.y > size.height || p.x < 0 || p.x > size.width) continue;

      paint.color = p.color;

      canvas.save();
      canvas.translate(p.x, p.y);
      canvas.rotate(p.angle);

      if (p.shape == _ParticleShape.circle) {
        canvas.drawOval(
          Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * 0.6),
          paint,
        );
      } else {
        canvas.drawRect(
          Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * 0.5),
          paint,
        );
      }

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
