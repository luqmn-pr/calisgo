import 'dart:ui';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/menulis_data.dart';
import 'tracing_validator.dart';

// ─── Enum ─────────────────────────────────────────────────────
enum TracingPhase { idle, tracing, complete, error }
enum MenulisCategory { angka, huruf }

// ─── State ────────────────────────────────────────────────────
class MenulisState {
  final MenulisCategory category;
  final int currentLetterIndex;
  final int currentStrokeIndex;
  final List<Offset> currentPath;
  final List<List<Offset>> completedStrokes;
  final TracingPhase phase;
  final double accuracy;
  final int score;
  final String feedbackMessage;
  final List<LetterStroke> items;

  const MenulisState({
    this.category = MenulisCategory.angka,
    this.currentLetterIndex = 0,
    this.currentStrokeIndex = 0,
    this.currentPath = const [],
    this.completedStrokes = const [],
    this.phase = TracingPhase.idle,
    this.accuracy = 0.0,
    this.score = 0,
    this.feedbackMessage = '',
    this.items = const [],
  });

  MenulisState copyWith({
    MenulisCategory? category,
    int? currentLetterIndex,
    int? currentStrokeIndex,
    List<Offset>? currentPath,
    List<List<Offset>>? completedStrokes,
    TracingPhase? phase,
    double? accuracy,
    int? score,
    String? feedbackMessage,
    List<LetterStroke>? items,
  }) =>
      MenulisState(
        category: category ?? this.category,
        currentLetterIndex: currentLetterIndex ?? this.currentLetterIndex,
        currentStrokeIndex: currentStrokeIndex ?? this.currentStrokeIndex,
        currentPath: currentPath ?? this.currentPath,
        completedStrokes: completedStrokes ?? this.completedStrokes,
        phase: phase ?? this.phase,
        accuracy: accuracy ?? this.accuracy,
        score: score ?? this.score,
        feedbackMessage: feedbackMessage ?? this.feedbackMessage,
        items: items ?? this.items,
      );

  LetterStroke get currentLetter => items[currentLetterIndex];
  bool get isLastStroke =>
      currentStrokeIndex >= currentLetter.strokes.length - 1;
}

// ─── Notifier ─────────────────────────────────────────────────
class MenulisNotifier extends StateNotifier<MenulisState> {
  static const double kProximityThreshold =
      TracingValidator.defaultProximityThreshold;
  static const double kMinAccuracy = TracingValidator.defaultMinAccuracy;

  MenulisNotifier()
      : super(MenulisState(category: MenulisCategory.angka, items: MenulisData.angka));

  void setCategory(MenulisCategory newCategory) {
    if (state.category == newCategory) return;
    state = MenulisState(
      category: newCategory,
      items: newCategory == MenulisCategory.angka ? MenulisData.angka : MenulisData.huruf,
      score: state.score,
    );
  }

  void startStroke(Offset normalized) {
    state = state.copyWith(
      phase: TracingPhase.tracing,
      currentPath: [normalized],
    );
  }

  void updateStroke(Offset normalized) {
    if (state.phase != TracingPhase.tracing) return;
    state = state.copyWith(
      currentPath: [...state.currentPath, normalized],
    );
  }

  void endStroke(Size canvasSize) {
    if (state.phase != TracingPhase.tracing) return;

    final targetStroke =
        state.currentLetter.strokes[state.currentStrokeIndex];
    final targetCheckpoints =
        state.currentLetter.checkpoints[state.currentStrokeIndex];
    
    final accuracy = TracingValidator.computeAccuracy(
      state.currentPath,
      targetCheckpoints,
      targetStroke,
      proximityThreshold: kProximityThreshold,
    );

    if (accuracy >= kMinAccuracy) {
      final completed = [...state.completedStrokes, state.currentPath];

      if (state.isLastStroke) {
        // All strokes done!
        state = state.copyWith(
          completedStrokes: completed,
          currentPath: [],
          phase: TracingPhase.complete,
          accuracy: accuracy,
          score: state.score + (accuracy * 10).round(),
          feedbackMessage: _getPositiveFeedback(),
        );
        
        // Auto-advance after delay
        Future.delayed(const Duration(milliseconds: 1500), () {
          if (mounted && state.phase == TracingPhase.complete) {
            nextLetter();
          }
        });
      } else {
        // Next stroke
        state = state.copyWith(
          completedStrokes: completed,
          currentPath: [],
          currentStrokeIndex: state.currentStrokeIndex + 1,
          phase: TracingPhase.idle,
          accuracy: accuracy,
          feedbackMessage: 'Bagus! Lanjutkan stroke berikutnya ✓',
        );
      }
    } else {
      state = state.copyWith(
        currentPath: [],
        phase: TracingPhase.error,
        feedbackMessage: 'Coba lagi ya! Ikuti garis putus-putus 😊',
      );
      
      // Auto-dismiss error overlay after a short delay
      Future.delayed(const Duration(milliseconds: 1500), () {
        if (mounted && state.phase == TracingPhase.error) {
          clearStroke();
        }
      });
    }
  }

  void clearStroke() {
    state = state.copyWith(
      currentPath: [],
      phase: TracingPhase.idle,
      feedbackMessage: '',
    );
  }

  void selectLetter(int index) {
    if (index < 0 || index >= state.items.length) return;
    if (index == state.currentLetterIndex) return;
    state = MenulisState(
      category: state.category,
      items: state.items,
      currentLetterIndex: index,
      score: state.score,
    );
  }

  void nextLetter() {
    final next = (state.currentLetterIndex + 1) % state.items.length;
    state = MenulisState(
      category: state.category,
      items: state.items,
      currentLetterIndex: next,
      score: state.score,
    );
  }

  void prevLetter() {
    final prev =
        (state.currentLetterIndex - 1 + state.items.length) %
            state.items.length;
    state = MenulisState(
      category: state.category,
      items: state.items,
      currentLetterIndex: prev,
      score: state.score,
    );
  }

  void reset() {
    state = MenulisState(category: state.category, items: state.items, score: state.score);
  }

  String _getPositiveFeedback() {
    const messages = [
      'Wah, kamu hebat!',
      'Bagus sekali!',
      'Luar biasa!',
      'Mantap!',
      'Kamu bisa!',
    ];
    return messages[DateTime.now().second % messages.length];
  }
}

// ─── Provider ─────────────────────────────────────────────────
final menulisProvider =
    StateNotifierProvider<MenulisNotifier, MenulisState>((ref) {
  return MenulisNotifier();
});
