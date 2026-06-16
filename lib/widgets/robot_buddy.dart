import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/story_provider.dart';

class RobotBuddy extends StatefulWidget {
  const RobotBuddy({super.key});

  @override
  State<RobotBuddy> createState() => _RobotBuddyState();
}

class _RobotBuddyState extends State<RobotBuddy> with TickerProviderStateMixin {
  late AnimationController _bounceController;
  late AnimationController _mouthController;
  late Animation<double> _bounceAnimation;
  
  Timer? _blinkTimer;
  bool _isBlinking = false;
  double _headShakeOffset = 0.0;

  @override
  void initState() {
    super.initState();

    // Idle bounce animation (floating effect)
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _bounceAnimation = Tween<double>(begin: -8.0, end: 8.0).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.easeInOut),
    );

    // Mouth animation for speaking state
    _mouthController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    )..repeat(reverse: true);

    // Periodic blink timer
    _blinkTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (mounted) {
        setState(() {
          _isBlinking = true;
        });
        Future.delayed(const Duration(milliseconds: 150), () {
          if (mounted) {
            setState(() {
              _isBlinking = false;
            });
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _bounceController.dispose();
    _mouthController.dispose();
    _blinkTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StoryProvider>();
    final ttsState = provider.ttsState;
    final quizState = provider.quizState;

    if (ttsState == TtsState.playing) {
      if (!_mouthController.isAnimating) {
        _mouthController.repeat(reverse: true);
      }
    } else {
      if (_mouthController.isAnimating) {
        _mouthController.stop();
        _mouthController.value = 0.0;
      }
    }

    if (quizState == QuizState.incorrect) {
      _headShakeOffset = 18.0 * math.sin(_mouthController.value * 2 * math.pi);
    } else {
      _headShakeOffset = 0.0;
    }

    return AnimatedBuilder(
      animation: Listenable.merge([_bounceController, _mouthController]),
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(_headShakeOffset, _bounceAnimation.value),
          child: CustomPaint(
            size: const Size(200, 220),
            painter: RobotPainter(
              ttsState: ttsState,
              quizState: quizState,
              mouthValue: _mouthController.value,
              isBlinking: _isBlinking,
            ),
          ),
        );
      },
    );
  }
}

class RobotPainter extends CustomPainter {
  final TtsState ttsState;
  final QuizState quizState;
  final double mouthValue;
  final bool isBlinking;

  RobotPainter({
    required this.ttsState,
    required this.quizState,
    required this.mouthValue,
    required this.isBlinking,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    final double cy = size.height / 2;

    // 1. Antennas
    final antennaPaint = Paint()
      ..color = const Color(0xFF6C5CE7).withOpacity(0.7)
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final bulbPaint = Paint()
      ..style = PaintingStyle.fill;

    final glowPaint = Paint()
      ..style = PaintingStyle.fill;

    double pulse = 1.0;
    if (ttsState == TtsState.playing) {
      pulse = 1.0 + 0.3 * math.sin(mouthValue * math.pi);
    } else if (quizState == QuizState.success) {
      pulse = 1.5;
    }

    // Left Antenna
    final leftAntPath = Path()
      ..moveTo(cx - 30, cy - 50)
      ..quadraticBezierTo(cx - 52, cy - 80, cx - 45, cy - 100);
    canvas.drawPath(leftAntPath, antennaPaint);
    
    Color accentColor = _getAntennaColor(quizState, ttsState);
    bulbPaint.color = accentColor;
    glowPaint.color = accentColor.withOpacity(0.3);
    // Draw neon glow for Left bulb
    canvas.drawCircle(Offset(cx - 45, cy - 100), 14 * pulse, glowPaint);
    canvas.drawCircle(Offset(cx - 45, cy - 100), 8 * pulse, bulbPaint);

    // Right Antenna
    final rightAntPath = Path()
      ..moveTo(cx + 30, cy - 50)
      ..quadraticBezierTo(cx + 52, cy - 80, cx + 45, cy - 100);
    canvas.drawPath(rightAntPath, antennaPaint);
    
    // Draw neon glow for Right bulb
    canvas.drawCircle(Offset(cx + 45, cy - 100), 14 * pulse, glowPaint);
    canvas.drawCircle(Offset(cx + 45, cy - 100), 8 * pulse, bulbPaint);

    // Antenna Base Connection
    final basePaint = Paint()
      ..color = const Color(0xFF5352ED)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy - 52), width: 66, height: 12),
        const Radius.circular(6),
      ),
      basePaint,
    );

    // 2. Ears
    final earPaint = Paint()
      ..color = const Color(0xFF2F3542)
      ..style = PaintingStyle.fill;

    // Left Ear
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - 62, cy - 25, 12, 40),
        const Radius.circular(5),
      ),
      earPaint,
    );
    // Right Ear
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx + 50, cy - 25, 12, 40),
        const Radius.circular(5),
      ),
      earPaint,
    );

    // 3. Main Head Body (Metallic steel grey with slight gradients)
    final headPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF3F4E5A), Color(0xFF2C3E50)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromCenter(center: Offset(cx, cy), width: 110, height: 95))
      ..style = PaintingStyle.fill;

    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.4)
      ..style = PaintingStyle.fill;

    final headRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, cy), width: 110, height: 95),
      const Radius.circular(26),
    );

    canvas.drawRRect(headRect.shift(const Offset(0, 7)), shadowPaint);
    canvas.drawRRect(headRect, headPaint);

    // Subtle highlighted border on the head to look premium
    final borderPaint = Paint()
      ..color = Colors.white.withOpacity(0.12)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
    canvas.drawRRect(headRect, borderPaint);

    // 4. Face Screen (Dark glass inside head)
    final screenPaint = Paint()
      ..color = const Color(0xFF131419) // Pitch dark glass
      ..style = PaintingStyle.fill;

    final screenRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, cy + 2), width: 92, height: 75),
      const Radius.circular(18),
    );
    canvas.drawRRect(screenRect, screenPaint);

    // 5. Blushing cheeks (on success)
    if (quizState == QuizState.success) {
      final blushPaint = Paint()
        ..color = Colors.pinkAccent.withOpacity(0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      canvas.drawCircle(Offset(cx - 26, cy + 18), 12, blushPaint);
      canvas.drawCircle(Offset(cx + 26, cy + 18), 12, blushPaint);
    }

    // 6. Eyes (Neon glowing styles)
    final Color mainEyeColor = _getEyeColor(quizState);
    final eyePaint = Paint()
      ..color = mainEyeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.5
      ..strokeCap = StrokeCap.round;

    final eyeGlowPaint = Paint()
      ..color = mainEyeColor.withOpacity(0.3)
      ..style = PaintingStyle.fill;

    final double eyeY = cy - 8;
    final double leftEyeX = cx - 22;
    final double rightEyeX = cx + 22;

    if (isBlinking && quizState != QuizState.success && quizState != QuizState.incorrect) {
      // closed blinking eyes
      canvas.drawLine(Offset(leftEyeX - 6, eyeY), Offset(leftEyeX + 6, eyeY), eyePaint);
      canvas.drawLine(Offset(rightEyeX - 6, eyeY), Offset(rightEyeX + 6, eyeY), eyePaint);
    } else {
      switch (quizState) {
        case QuizState.success:
          // Cheerful arches with glowing backup arches
          final happyPathLeft = Path()
            ..moveTo(leftEyeX - 8, eyeY + 4)
            ..quadraticBezierTo(leftEyeX, eyeY - 6, leftEyeX + 8, eyeY + 4);
          final happyPathRight = Path()
            ..moveTo(rightEyeX - 8, eyeY + 4)
            ..quadraticBezierTo(rightEyeX, eyeY - 6, rightEyeX + 8, eyeY + 4);
          
          final glowPathLeft = Path()
            ..moveTo(leftEyeX - 10, eyeY + 5)
            ..quadraticBezierTo(leftEyeX, eyeY - 8, leftEyeX + 10, eyeY + 5);
          final glowPathRight = Path()
            ..moveTo(rightEyeX - 10, eyeY + 5)
            ..quadraticBezierTo(rightEyeX, eyeY - 8, rightEyeX + 10, eyeY + 5);
          
          final archGlowPaint = Paint()
            ..color = mainEyeColor.withOpacity(0.25)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 10
            ..strokeCap = StrokeCap.round;

          canvas.drawPath(glowPathLeft, archGlowPaint);
          canvas.drawPath(glowPathRight, archGlowPaint);
          canvas.drawPath(happyPathLeft, eyePaint);
          canvas.drawPath(happyPathRight, eyePaint);
          break;

        case QuizState.incorrect:
          // Dizzy cross eyes
          // Left Eye (X)
          canvas.drawLine(Offset(leftEyeX - 6, eyeY - 6), Offset(leftEyeX + 6, eyeY + 6), eyePaint);
          canvas.drawLine(Offset(leftEyeX + 6, eyeY - 6), Offset(leftEyeX - 6, eyeY + 6), eyePaint);
          // Right Eye (X)
          canvas.drawLine(Offset(rightEyeX - 6, eyeY - 6), Offset(rightEyeX + 6, eyeY + 6), eyePaint);
          canvas.drawLine(Offset(rightEyeX + 6, eyeY - 6), Offset(rightEyeX - 6, eyeY + 6), eyePaint);
          break;

        default:
          // Neon circles (inner and outer glow)
          eyePaint.style = PaintingStyle.fill;
          // Outer glow
          canvas.drawCircle(Offset(leftEyeX, eyeY), 12, eyeGlowPaint);
          canvas.drawCircle(Offset(rightEyeX, eyeY), 12, eyeGlowPaint);
          // Inner core
          canvas.drawCircle(Offset(leftEyeX, eyeY), 7.5, eyePaint);
          canvas.drawCircle(Offset(rightEyeX, eyeY), 7.5, eyePaint);
          break;
      }
    }

    // 7. Mouth (Dynamic glowing waveform)
    final Color mainMouthColor = _getMouthColor(quizState);
    final mouthPaint = Paint()
      ..color = mainMouthColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round;

    final double mouthY = cy + 18;

    if (quizState == QuizState.success) {
      final smilePath = Path()
        ..moveTo(cx - 16, mouthY - 3)
        ..quadraticBezierTo(cx, mouthY + 9, cx + 16, mouthY - 3);
      canvas.drawPath(smilePath, mouthPaint);
    } else if (quizState == QuizState.incorrect) {
      canvas.drawLine(Offset(cx - 10, mouthY), Offset(cx + 10, mouthY), mouthPaint);
    } else if (ttsState == TtsState.playing) {
      // Voice analyzer waveform
      final wavePath = Path();
      wavePath.moveTo(cx - 22, mouthY);
      
      const int steps = 6;
      final double widthStep = 44.0 / steps;
      for (int i = 0; i <= steps; i++) {
        final double x = (cx - 22) + (i * widthStep);
        final double factor = math.sin((i / steps) * math.pi);
        final double y = mouthY + (9.5 * math.sin(mouthValue * 2 * math.pi + i) * factor);
        if (i == 0) {
          wavePath.moveTo(x, y);
        } else {
          wavePath.lineTo(x, y);
        }
      }
      // Draw a subtle wider glowing shadow behind the line
      final mouthGlowPaint = Paint()
        ..color = mainMouthColor.withOpacity(0.2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(wavePath, mouthGlowPaint);
      canvas.drawPath(wavePath, mouthPaint);
    } else {
      // Gentle smile
      final idlePath = Path()
        ..moveTo(cx - 12, mouthY - 1)
        ..quadraticBezierTo(cx, mouthY + 4, cx + 12, mouthY - 1);
      canvas.drawPath(idlePath, mouthPaint);
    }

    // 8. Body / Base Neck
    final bodyPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF34495E), Color(0xFF2C3E50)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(cx - 55, cy + 50, 110, 35))
      ..style = PaintingStyle.fill;
    
    // Neck connection
    canvas.drawRect(
      Rect.fromCenter(center: Offset(cx, cy + 51), width: 26, height: 10),
      bodyPaint,
    );

    // Shoulders
    final shoulderPath = Path()
      ..moveTo(cx - 38, cy + 56)
      ..lineTo(cx + 38, cy + 56)
      ..lineTo(cx + 52, cy + 85)
      ..lineTo(cx - 52, cy + 85)
      ..close();
    canvas.drawPath(shoulderPath, bodyPaint);
  }

  Color _getAntennaColor(QuizState quiz, TtsState tts) {
    if (quiz == QuizState.success) return const Color(0xFF00FFCC);
    if (quiz == QuizState.incorrect) return const Color(0xFFFF7675);
    if (tts == TtsState.playing) return const Color(0xFFFFD166);
    if (tts == TtsState.loading) return const Color(0xFF00FFCC);
    return const Color(0xFF6C5CE7);
  }

  Color _getEyeColor(QuizState quiz) {
    if (quiz == QuizState.success) return const Color(0xFF00FFCC);
    if (quiz == QuizState.incorrect) return const Color(0xFFFF7675);
    return const Color(0xFF00FFCC); // Neon cyan
  }

  Color _getMouthColor(QuizState quiz) {
    if (quiz == QuizState.success) return const Color(0xFF00FFCC);
    if (quiz == QuizState.incorrect) return const Color(0xFFFF7675);
    return Colors.white;
  }

  @override
  bool shouldRepaint(covariant RobotPainter oldDelegate) {
    return oldDelegate.ttsState != ttsState ||
        oldDelegate.quizState != quizState ||
        oldDelegate.mouthValue != mouthValue ||
        oldDelegate.isBlinking != isBlinking;
  }
}
