import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../models/quiz_model.dart';

enum TtsState { idle, loading, playing, completed, failed }
enum QuizState { hidden, active, incorrect, success }

class StoryProvider with ChangeNotifier {
  final FlutterTts _flutterTts = FlutterTts();

  TtsState _ttsState = TtsState.idle;
  QuizState _quizState = QuizState.hidden;
  String? _errorMessage;
  QuizModel? _quiz;
  String? _selectedOption;
  bool _isDisposed = false;

  // The story text to narrate
  final String storyText = "Once upon a time, a clever little robot named Pip lost his shiny blue gear in the Whispering Woods...";

  // JSON payload representing the quiz from the backend
  final String _quizJson = '''
  {
    "question": "What colour was Pip the Robot's lost gear?",
    "options": ["Red", "Green", "Blue", "Yellow"],
    "answer": "Blue"
  }
  ''';

  StoryProvider() {
    _initTts();
    _loadQuiz();
  }

  TtsState get ttsState => _ttsState;
  QuizState get quizState => _quizState;
  String? get errorMessage => _errorMessage;
  QuizModel? get quiz => _quiz;
  String? get selectedOption => _selectedOption;

  void _initTts() {
    _flutterTts.setStartHandler(() {
      _updateTtsState(TtsState.playing);
    });

    _flutterTts.setCompletionHandler(() {
      _updateTtsState(TtsState.completed);
      _revealQuiz();
    });

    _flutterTts.setCancelHandler(() {
      _updateTtsState(TtsState.idle);
    });

    _flutterTts.setErrorHandler((msg) {
      _errorMessage = "Oops! I lost my voice. Let's try again! (Error: $msg)";
      _updateTtsState(TtsState.failed);
    });
  }

  void _loadQuiz() {
    try {
      final Map<String, dynamic> data = jsonDecode(_quizJson);
      _quiz = QuizModel.fromJson(data);
    } catch (e) {
      if (kDebugMode) {
        print("Error decoding quiz JSON: $e");
      }
    }
  }

  void _updateTtsState(TtsState state) {
    if (_isDisposed) return;
    _ttsState = state;
    if (state == TtsState.playing) {
      _errorMessage = null;
    }
    notifyListeners();
  }

  void _revealQuiz() {
    if (_isDisposed) return;
    _quizState = QuizState.active;
    notifyListeners();
  }

  Future<void> readStory() async {
    if (_ttsState == TtsState.playing) return;

    _updateTtsState(TtsState.loading);
    try {
      // Configure for a kid-friendly narrative voice
      await _flutterTts.setLanguage("en-US");
      await _flutterTts.setSpeechRate(0.45); // Slower speech rate for children
      await _flutterTts.setPitch(1.25); // Bright, friendly, slightly high-pitched voice
      
      // Start text-to-speech
      final result = await _flutterTts.speak(storyText);
      if (result == 0) {
        throw Exception("TTS Engine returned a failure code.");
      }
    } catch (e) {
      _errorMessage = "Oh no! The storybook is stuck. Let's try again!";
      _updateTtsState(TtsState.failed);
    }
  }

  Future<void> stopStory() async {
    try {
      await _flutterTts.stop();
      _updateTtsState(TtsState.idle);
    } catch (e) {
      if (kDebugMode) {
        print("Error stopping TTS: $e");
      }
    }
  }

  void selectOption(String option) {
    if (_quizState == QuizState.success || _quiz == null) return;
    _selectedOption = option;

    if (option == _quiz!.answer) {
      _quizState = QuizState.success;
    } else {
      _quizState = QuizState.incorrect;
      // Revert back to active after a delay, allowing retry
      Future.delayed(const Duration(milliseconds: 1000), () {
        if (_quizState == QuizState.incorrect && !_isDisposed) {
          _quizState = QuizState.active;
          notifyListeners();
        }
      });
    }
    notifyListeners();
  }

  void resetQuiz() {
    _selectedOption = null;
    _quizState = QuizState.hidden;
    _updateTtsState(TtsState.idle);
  }

  @override
  void dispose() {
    _isDisposed = true;
    _flutterTts.stop();
    super.dispose();
  }
}
