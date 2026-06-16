import 'dart:ui';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/story_provider.dart';

class ShakeWidget extends StatefulWidget {
  final Widget child;
  final double offset;
  final Duration duration;

  const ShakeWidget({
    super.key,
    required this.child,
    this.offset = 12.0,
    this.duration = const Duration(milliseconds: 500),
  });

  @override
  State<ShakeWidget> createState() => ShakeWidgetState();
}

class ShakeWidgetState extends State<ShakeWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void shake() {
    _controller.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final double t = _controller.value;
        if (t == 0.0 || t == 1.0) return child!;
        final double dx = widget.offset * math.sin(t * 3.5 * 2 * math.pi);
        return Transform.translate(
          offset: Offset(dx, 0),
          child: child,
        );
      },
    );
  }
}

class QuizCard extends StatefulWidget {
  const QuizCard({super.key});

  @override
  State<QuizCard> createState() => _QuizCardState();
}

class _QuizCardState extends State<QuizCard> {
  final GlobalKey<ShakeWidgetState> _shakeKey = GlobalKey<ShakeWidgetState>();

  void _handleOptionTap(String option, StoryProvider provider) {
    if (provider.quizState == QuizState.success) return;

    final isCorrect = option == provider.quiz?.answer;
    provider.selectOption(option);

    if (!isCorrect) {
      _shakeKey.currentState?.shake();
      HapticFeedback.vibrate();
    } else {
      HapticFeedback.mediumImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StoryProvider>();
    final quiz = provider.quiz;
    final quizState = provider.quizState;

    if (quizState == QuizState.hidden || quiz == null) {
      return const SizedBox.shrink();
    }

    return ShakeWidget(
      key: _shakeKey,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28.0),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16.0, sigmaY: 16.0),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.06), // Glassmorphism container
                borderRadius: BorderRadius.circular(28.0),
                border: Border.all(
                  color: quizState == QuizState.success
                      ? const Color(0xFF00FFCC).withOpacity(0.4) // Neon success border
                      : Colors.white.withOpacity(0.12),
                  width: quizState == QuizState.success ? 2.0 : 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header tag
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 6.0),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(16.0),
                        border: Border.all(color: Colors.white.withOpacity(0.06)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            quizState == QuizState.success ? "🎉" : "🤔",
                            style: const TextStyle(fontSize: 16),
                          ),
                          const SizedBox(width: 8.0),
                          Text(
                            quizState == QuizState.success ? "SOLVED!" : "QUIZ TIME",
                            style: TextStyle(
                              color: quizState == QuizState.success
                                  ? const Color(0xFF00FFCC)
                                  : const Color(0xFF9F8FFF), // Pastel purple
                              fontSize: 11.0,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20.0),

                  // Question text
                  Text(
                    quiz.question,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20.0,
                      fontWeight: FontWeight.w800,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 20.0),

                  // Options list
                  ...quiz.options.map((option) => _buildOptionButton(option, provider)),

                  // Success Banner
                  if (quizState == QuizState.success) ...[
                    const SizedBox(height: 16.0),
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 14.0),
                      decoration: BoxDecoration(
                        color: const Color(0xFF00FFCC).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20.0),
                        border: Border.all(color: const Color(0xFF00FFCC).withOpacity(0.2)),
                      ),
                      child: const Center(
                        child: Text(
                          "Brilliant! You got it right! 🌟",
                          style: TextStyle(
                            color: Color(0xFF00FFCC),
                            fontSize: 16.0,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12.0),
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20.0),
                        gradient: const LinearGradient(
                          colors: [Color(0xFF6C5CE7), Color(0xFF5352ED)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: ElevatedButton(
                        onPressed: () => provider.resetQuiz(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          foregroundColor: Colors.white,
                          shadowColor: Colors.transparent,
                          padding: const EdgeInsets.symmetric(vertical: 16.0),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20.0),
                          ),
                        ),
                        child: const Text(
                          "Play Again",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16.0,
                          ),
                        ),
                      ),
                    )
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOptionButton(String option, StoryProvider provider) {
    final quizState = provider.quizState;
    final isSelected = provider.selectedOption == option;
    final isCorrect = option == provider.quiz?.answer;

    Color cardColor = Colors.white.withOpacity(0.04);
    Color borderColor = Colors.white.withOpacity(0.12);
    Color textColor = Colors.white.withOpacity(0.85);
    Widget? icon;

    if (isSelected) {
      if (isCorrect) {
        cardColor = const Color(0xFF00FFCC).withOpacity(0.18);
        borderColor = const Color(0xFF00FFCC);
        textColor = const Color(0xFF00FFCC);
        icon = const Icon(Icons.check_circle, color: Color(0xFF00FFCC), size: 24);
      } else {
        cardColor = const Color(0xFFFF7675).withOpacity(0.18);
        borderColor = const Color(0xFFFF7675);
        textColor = const Color(0xFFFF7675);
        icon = const Icon(Icons.cancel, color: Color(0xFFFF7675), size: 24);
      }
    } else if (quizState == QuizState.success) {
      cardColor = Colors.white.withOpacity(0.02);
      borderColor = Colors.white.withOpacity(0.05);
      textColor = Colors.white.withOpacity(0.3);
    }

    return GestureDetector(
      onTap: () => _handleOptionTap(option, provider),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 12.0),
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(20.0),
          border: Border.all(color: borderColor, width: 2.0),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                option,
                style: TextStyle(
                  color: textColor,
                  fontSize: 17.0,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ?icon,
          ],
        ),
      ),
    );
  }
}
