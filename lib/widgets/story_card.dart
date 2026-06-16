import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/story_provider.dart';

class StoryCard extends StatelessWidget {
  const StoryCard({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StoryProvider>();
    final ttsState = provider.ttsState;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28.0),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16.0, sigmaY: 16.0),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.06), // Frosted glass effect
              borderRadius: BorderRadius.circular(28.0),
              border: Border.all(
                color: ttsState == TtsState.playing
                    ? const Color(0xFFFF7675).withOpacity(0.4) // Active neon borders
                    : Colors.white.withOpacity(0.12),
                width: ttsState == TtsState.playing ? 2.0 : 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Category tag
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 6.0),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(16.0),
                      border: Border.all(color: Colors.white.withOpacity(0.06)),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          "📖",
                          style: TextStyle(fontSize: 16),
                        ),
                        SizedBox(width: 8.0),
                        Text(
                          "STORY TIME",
                          style: TextStyle(
                            color: Color(0xFFFF7675), // Soft pastel orange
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

                // Narrative text
                Text(
                  provider.storyText,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.92),
                    fontSize: 18.0,
                    fontWeight: FontWeight.w600,
                    height: 1.6,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 24.0),

                // Action Button
                _buildActionButton(context, provider),

                // Error display
                if (provider.errorMessage != null) ...[
                  const SizedBox(height: 12.0),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
                    decoration: BoxDecoration(
                      color: Colors.redAccent.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16.0),
                      border: Border.all(color: Colors.redAccent.withOpacity(0.2)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline, color: Color(0xFFFF7675), size: 20.0),
                        const SizedBox(width: 8.0),
                        Expanded(
                          child: Text(
                            provider.errorMessage!,
                            style: const TextStyle(
                              color: Color(0xFFFF7675),
                              fontSize: 13.0,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton(BuildContext context, StoryProvider provider) {
    final state = provider.ttsState;

    switch (state) {
      case TtsState.loading:
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20.0),
            color: Colors.white.withOpacity(0.08),
            border: Border.all(color: Colors.white.withOpacity(0.06)),
          ),
          child: ElevatedButton.icon(
            onPressed: null,
            icon: const SizedBox(
              width: 18.0,
              height: 18.0,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFF7675)),
              ),
            ),
            label: const Text(
              "Preparing voice...",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16.0, color: Colors.white60),
            ),
            style: _buttonStyle(Colors.transparent, Colors.white60),
          ),
        );

      case TtsState.playing:
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20.0),
            boxShadow: [
              BoxShadow(
                color: Colors.redAccent.withOpacity(0.25),
                blurRadius: 16.0,
                spreadRadius: 1.0,
              ),
            ],
            gradient: const LinearGradient(
              colors: [Color(0xFFFF7675), Color(0xFFE84118)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: ElevatedButton.icon(
            onPressed: () => provider.stopStory(),
            icon: const Icon(Icons.stop_rounded, size: 26.0),
            label: const Text(
              "Stop Narration",
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16.0),
            ),
            style: _buttonStyle(Colors.transparent, Colors.white),
          ),
        );

      default:
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20.0),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFF7675).withOpacity(0.35),
                blurRadius: 18.0,
                offset: const Offset(0, 6),
              ),
            ],
            gradient: const LinearGradient(
              colors: [Color(0xFFFF7675), Color(0xFFFF9F43)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: ElevatedButton.icon(
            onPressed: () => provider.readStory(),
            icon: const Icon(Icons.volume_up_rounded, size: 26.0),
            label: const Text(
              "Read Me a Story!",
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16.0),
            ),
            style: _buttonStyle(Colors.transparent, Colors.white),
          ),
        );
    }
  }

  ButtonStyle _buttonStyle(Color bg, Color fg) {
    return ElevatedButton.styleFrom(
      backgroundColor: bg,
      foregroundColor: fg,
      shadowColor: Colors.transparent,
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.0),
      ),
      elevation: 0,
    );
  }
}
