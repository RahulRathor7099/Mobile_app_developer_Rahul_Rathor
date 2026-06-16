import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:confetti/confetti.dart';

import 'providers/story_provider.dart';
import 'widgets/robot_buddy.dart';
import 'widgets/story_card.dart';
import 'widgets/quiz_card.dart';

void main() {
  runApp(const PebloChallengeApp());
}

class PebloChallengeApp extends StatelessWidget {
  const PebloChallengeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Peblo Story Buddy',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6C5CE7),
          primary: const Color(0xFF6C5CE7),
          secondary: const Color(0xFFFF7675),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: ChangeNotifierProvider(
        create: (_) => StoryProvider(),
        child: const StoryBuddyPage(),
      ),
    );
  }
}

class StoryBuddyPage extends StatefulWidget {
  const StoryBuddyPage({super.key});

  @override
  State<StoryBuddyPage> createState() => _StoryBuddyPageState();
}

class _StoryBuddyPageState extends State<StoryBuddyPage> {
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StoryProvider>();
    final quizState = provider.quizState;

    if (quizState == QuizState.success) {
      _confettiController.play();
    } else {
      _confettiController.stop();
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0A0B10), // Deep obsidian background
      body: Stack(
        children: [
          // 1. Ambient Glowing Orbs in the background (Premium glassmorphism setup)
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFFF7675).withOpacity(0.18), // Soft Warm Rose Glow
              ),
            ),
          ),
          Positioned(
            bottom: -50,
            left: -100,
            child: Container(
              width: 350,
              height: 350,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF00FFCC).withOpacity(0.12), // Neon Cyan Glow
              ),
            ),
          ),
          Positioned(
            top: 250,
            left: 50,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF6C5CE7).withOpacity(0.15), // Deep Indigo Glow
              ),
            ),
          ),

          // Apply blur filter over the whole background
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 90.0, sigmaY: 90.0),
              child: const SizedBox.shrink(),
            ),
          ),

          // 2. Main Content Scroll View
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  const SizedBox(height: 16.0),
                  _buildHeader(),
                  const SizedBox(height: 12.0),

                  // Animated Buddy Pip
                  const RobotBuddy(),
                  const SizedBox(height: 12.0),

                  // Story Card
                  const StoryCard(),

                  // Quiz Card
                  const QuizCard(),
                  
                  const SizedBox(height: 32.0),
                ],
              ),
            ),
          ),

          // 3. Confetti celebration
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [
                Color(0xFF00FFCC),
                Color(0xFFFF7675),
                Color(0xFF6C5CE7),
                Colors.yellowAccent,
                Colors.lightBlueAccent,
              ],
              numberOfParticles: 40,
              gravity: 0.18,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8.0),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.07),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withOpacity(0.15),
                    width: 1.0,
                  ),
                ),
                child: const Text(
                  "🤖",
                  style: TextStyle(fontSize: 24.0),
                ),
              ),
              const SizedBox(width: 12.0),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "PEBLO",
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.5),
                      fontSize: 11.0,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 4.0,
                    ),
                  ),
                  const Text(
                    "Story Buddy",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18.0,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ],
          ),
          IconButton(
            onPressed: () {
              Provider.of<StoryProvider>(context, listen: false).resetQuiz();
            },
            icon: const Icon(Icons.refresh_rounded),
            color: Colors.white.withOpacity(0.8),
            tooltip: "Reset App",
            style: IconButton.styleFrom(
              backgroundColor: Colors.white.withOpacity(0.06),
              side: BorderSide(color: Colors.white.withOpacity(0.12)),
            ),
          ),
        ],
      ),
    );
  }
}
