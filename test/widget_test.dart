import 'package:flutter_test/flutter_test.dart';
import 'package:peblo_challenge/main.dart';
import 'package:peblo_challenge/providers/story_provider.dart';

void main() {
  group('StoryProvider Tests', () {
    test('Initial State is correct', () {
      final provider = StoryProvider();
      expect(provider.ttsState, TtsState.idle);
      expect(provider.quizState, QuizState.hidden);
      expect(provider.selectedOption, isNull);
      expect(provider.errorMessage, isNull);
      expect(provider.quiz, isNotNull);
      expect(provider.quiz!.question, "What colour was Pip the Robot's lost gear?");
      expect(provider.quiz!.options, ["Red", "Green", "Blue", "Yellow"]);
      expect(provider.quiz!.answer, "Blue");
    });

    test('Selecting wrong option changes state to incorrect', () {
      final provider = StoryProvider();
      // Emulate quiz being active/visible
      provider.selectOption("Red");
      expect(provider.selectedOption, "Red");
      expect(provider.quizState, QuizState.incorrect);
    });

    test('Selecting correct option changes state to success', () {
      final provider = StoryProvider();
      provider.selectOption("Blue");
      expect(provider.selectedOption, "Blue");
      expect(provider.quizState, QuizState.success);
    });

    test('Reset returns states to initial', () {
      final provider = StoryProvider();
      provider.selectOption("Blue");
      provider.resetQuiz();
      expect(provider.selectedOption, isNull);
      expect(provider.quizState, QuizState.hidden);
      expect(provider.ttsState, TtsState.idle);
    });
  });

  group('Widget Tests', () {
    testWidgets('App renders header, robot, and story card', (WidgetTester tester) async {
      await tester.pumpWidget(const PebloChallengeApp());

      // Check for Peblo header texts
      expect(find.text("PEBLO"), findsOneWidget);
      expect(find.text("Story Buddy"), findsOneWidget);

      // Check for story time card tag
      expect(find.text("STORY TIME"), findsOneWidget);

      // Check for the narration trigger button
      expect(find.text("Read Me a Story!"), findsOneWidget);

      // Quiz card should be hidden initially
      expect(find.text("QUIZ TIME"), findsNothing);
    });
  });
}
