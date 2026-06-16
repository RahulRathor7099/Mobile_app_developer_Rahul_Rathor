# Peblo Intern Challenge: AI Story Buddy & Quiz Component

A gamified, kid-friendly, and highly aesthetic Flutter application built for the Peblo Flutter and Swift Developer Intern Challenge.

---

## 🎨 Design Aesthetics & Kid-Friendly UI
- **Visuals**: A soft, premium pastel gradient background (soft neon-teal, lavender-indigo, and buttery yellow) that feels warm and modern.
- **The Buddy (Pip the Robot)**: Pip is drawn entirely via code using `CustomPainter` (vector art). Pip bounces gently in place, blinks periodically, wiggles his digital mouth wave when speaking, turns dizzy (`X X`) when a wrong answer is clicked, and beams with glowing pink cheeks and stars (`^ ^`) upon correct answers.
- **Micro-interactions**: The quiz card shakes and triggers haptic vibration (`HapticFeedback.vibrate()`) when an incorrect option is clicked. Correct answers trigger an explosive confetti celebration.

---

## 🛠️ Technical Q&A (Intern Challenge Requirements)

### 1. Framework Choice & Rationale
We chose **Flutter** for this application:
- **Cross-Platform Efficiency**: Flutter allows us to target both Android and iOS with a single high-fidelity codebase.
- **High-Performance Rendering**: Flutter's Impeller/Skia engine compiles down to native machine code, providing solid 60fps transitions and animations, which is critical for low-to-mid-range Android devices.
- **RAM Constraint (3GB)**: Compared to heavy JavaScript bridges (like React Native), Flutter's VM and ahead-of-time (AOT) compilation have a significantly lower memory footprint and startup time.

### 2. Transition State Management
Transitions are managed reactively via a state machine inside `StoryProvider` using the standard `provider` package:
- The TTS engine's `setCompletionHandler` callback is registered during initialization.
- As soon as the TTS narration finishes, the engine fires the callback, which calls `_revealQuiz()`.
- The state transitions from `TtsState.playing` to `TtsState.completed`, and `QuizState` transitions from `hidden` to `active`.
- The UI listens to `StoryProvider` and dynamically displays the quiz card with a clean animation.

### 3. Data-Driven Quiz Rendering
The quiz is entirely data-driven:
- The quiz parameters are parsed from a dynamic JSON payload into a `QuizModel`.
- Options are built iteratively using a `.map()` expression on `quiz.options`, meaning the UI automatically adjusts to accommodate any option count (e.g. 3, 4, or 5 options) without layout overflow.
- All strings, questions, and correct answers are read from the model, ensuring zero hardcoding.

### 4. Caching & Remote Audio Approach
Since the application uses the device's native TTS engine (`flutter_tts`), audio is synthesized on the fly and consumes zero storage or network bandwidth.
**If we were to integrate a remote TTS API (like ElevenLabs):**
1. We would hash the story text (e.g., using SHA-256) to create a unique identifier: `String cacheKey = sha256(text);`.
2. We would use `path_provider` to locate the local storage directory and check if a file named `${cacheKey}.mp3` exists.
3. If it exists, we load and play the file locally using `audioplayers`.
4. If it does not exist, we fetch the audio stream from the API, write the bytes to the local file (caching it), and play it.
This caching layer avoids duplicate API costs and enables offline audio playback.

### 5. Audio Loading and Failure States
We implemented five clear states in `TtsState`:
- `idle`: Ready to play.
- `loading`: Preparing the voice synthesizer.
- `playing`: Speech is actively playing.
- `completed`: Playback finished.
- `failed`: Engine failed.
If a TTS error occurs (e.g., engine initialization failure or missing voice package), the error is caught, the state transitions to `failed`, and a kid-friendly error card is displayed prompting the child to retry.

### 6. Performance Profiling & 3GB RAM Optimizations
To ensure 60fps animations on mid-range Android devices, we applied several optimizations:
- **Asset-Free Vector Drawing**: Instead of loading heavy Lottie JSON animations or PNG image files (which take up disk space and consume texture memory), the entire Robot character is drawn using vector math via `CustomPainter`. This reduces the app's payload and keeps memory usage incredibly low.
- **Granular Rebuilds**: We split components (Robot, StoryCard, QuizCard) into isolated, independent widgets. The blinking and bouncing animations of the robot only repaint the `RobotBuddy` canvas, without triggering unnecessary rebuilds of the static text fields or the rest of the widget tree.
- **Hardware-Accelerated Shake & Confetti**: The card shake and confetti particle animations are driven directly by the Flutter animation system, which utilizes hardware acceleration.

### 7. AI Usage & Judgment
- **Where assisted**: AI was used to draft initial custom painter paths and plan the state transitions.
- **Rejected suggestion**: The AI initially suggested importing a third-party shaking library (`flutter_shake_animated`) to perform the wrong-answer animation. We **rejected** this suggestion because adding external dependencies increases package size and potential dependency conflicts. Instead, we wrote a simple, lightweight 30-line `ShakeWidget` using Flutter's native `AnimationController`, ensuring maximum performance and zero overhead.

---

## 🧪 Verification & Running Tests
To verify the state machine and UI rendering, run:
```bash
flutter test
```
All unit and widget tests will execute and confirm that:
1. `StoryProvider` initializes, handles options, handles correct answers, and resets properly.
2. The homepage successfully renders the header, robot, and story time card.

