import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/audio/audio_provider.dart';
import '../data/tema_data_repository.dart';
import '../data/tumbuhan_data.dart';
import '../data/tumbuhan_model.dart';
import '../data/tumbuhan_storage.dart';

enum TumbuhanStep {
  susunKata(1, 'Susun Huruf', '🧩'),
  menulis(2, 'Menulis Kata', '✏️'),
  berhitung(3, 'Menghitung', '🧺'),
  mewarnai(4, 'Mewarnai', '🎨'),
  selesai(5, 'Selesai', '🎉');

  final int stepNumber;
  final String title;
  final String icon;
  const TumbuhanStep(this.stepNumber, this.title, this.icon);
}

class TumbuhanSessionState {
  final TumbuhanModel tumbuhan;
  final TumbuhanStep step;
  final Set<String> completedTumbuhanIds;
  final Set<TumbuhanStep> completedSteps;
  final bool isLoading;

  // Step 4 (Coloring) state: map of zoneId -> selected Color
  final Map<String, int> coloredZones; // zoneId -> color value (ARGB)

  // Step 3 (Berhitung 2 Keranjang) state:
  final int inBasket1;
  final int inBasket2;
  final int remainingOnTree;

  const TumbuhanSessionState({
    required this.tumbuhan,
    this.step = TumbuhanStep.susunKata,
    this.completedTumbuhanIds = const {},
    this.completedSteps = const {},
    this.isLoading = false,
    this.coloredZones = const {},
    this.inBasket1 = 0,
    this.inBasket2 = 0,
    this.remainingOnTree = 0,
  });

  bool get isCompleted => completedTumbuhanIds.contains(tumbuhan.id);

  bool get areAllStepsCompleted =>
      completedSteps.contains(TumbuhanStep.susunKata) &&
      completedSteps.contains(TumbuhanStep.menulis) &&
      completedSteps.contains(TumbuhanStep.berhitung) &&
      completedSteps.contains(TumbuhanStep.mewarnai);

  int get completedStepsCount => completedSteps
      .where((s) => s != TumbuhanStep.selesai)
      .length;

  TumbuhanStep? get firstUnfinishedStep {
    const sequence = [
      TumbuhanStep.susunKata,
      TumbuhanStep.menulis,
      TumbuhanStep.berhitung,
      TumbuhanStep.mewarnai,
    ];
    for (final s in sequence) {
      if (!completedSteps.contains(s)) {
        return s;
      }
    }
    return null;
  }

  TumbuhanSessionState copyWith({
    TumbuhanModel? tumbuhan,
    TumbuhanStep? step,
    Set<String>? completedTumbuhanIds,
    Set<TumbuhanStep>? completedSteps,
    bool? isLoading,
    Map<String, int>? coloredZones,
    int? inBasket1,
    int? inBasket2,
    int? remainingOnTree,
  }) {
    return TumbuhanSessionState(
      tumbuhan: tumbuhan ?? this.tumbuhan,
      step: step ?? this.step,
      completedTumbuhanIds: completedTumbuhanIds ?? this.completedTumbuhanIds,
      completedSteps: completedSteps ?? this.completedSteps,
      isLoading: isLoading ?? this.isLoading,
      coloredZones: coloredZones ?? this.coloredZones,
      inBasket1: inBasket1 ?? this.inBasket1,
      inBasket2: inBasket2 ?? this.inBasket2,
      remainingOnTree: remainingOnTree ?? this.remainingOnTree,
    );
  }
}

class TumbuhanNotifier extends StateNotifier<TumbuhanSessionState> {
  final SharedPreferences? _prefs;

  TumbuhanNotifier([this._prefs])
      : super(
          TumbuhanSessionState(
            tumbuhan: TumbuhanData.listTumbuhan.first,
            remainingOnTree: TumbuhanData.listTumbuhan.first.totalItemDipohon,
          ),
        ) {
    loadCompletedBadges();
  }

  Future<void> loadCompletedBadges() async {
    final completed = await TumbuhanStorage.getCompletedTumbuhan(prefs: _prefs);
    final steps = await _loadSavedSteps(state.tumbuhan.id, completed);
    if (!mounted) return;
    state = state.copyWith(
      completedTumbuhanIds: completed,
      completedSteps: steps,
    );
  }

  Future<Set<TumbuhanStep>> _loadSavedSteps(
      String id, Set<String> completedIds) async {
    final stepStrings = await TumbuhanStorage.getCompletedSteps(id, prefs: _prefs);
    final set = stepStrings.map((name) {
      return TumbuhanStep.values.firstWhere(
        (s) => s.name == name,
        orElse: () => TumbuhanStep.susunKata,
      );
    }).toSet();

    if (completedIds.contains(id)) {
      set.addAll([
        TumbuhanStep.susunKata,
        TumbuhanStep.menulis,
        TumbuhanStep.berhitung,
        TumbuhanStep.mewarnai,
      ]);
    }
    return set;
  }

  void startTumbuhan(String id) {
    final tumbuhan = TemaDataRepository.getItemById(id);
    startItem(tumbuhan);
  }

  /// Mulai item dari tema MANAPUN (Tumbuhan / Diriku / Lingkunganku / Binatang)
  /// Cocok dipakai oleh select screen tema selain Tumbuhan.
  void startItem(TumbuhanModel item) {
    final alreadyCompleted = state.completedTumbuhanIds.contains(item.id);
    state = TumbuhanSessionState(
      tumbuhan: item,
      step: TumbuhanStep.susunKata,
      completedTumbuhanIds: state.completedTumbuhanIds,
      completedSteps: alreadyCompleted
          ? {
              TumbuhanStep.susunKata,
              TumbuhanStep.menulis,
              TumbuhanStep.berhitung,
              TumbuhanStep.mewarnai,
            }
          : const {},
      coloredZones: const {},
      inBasket1: 0,
      inBasket2: 0,
      remainingOnTree: item.totalItemDipohon,
    );
    if (!alreadyCompleted) {
      _syncSavedSteps(item.id);
    }
  }

  Future<void> _syncSavedSteps(String id) async {
    final steps = await _loadSavedSteps(id, state.completedTumbuhanIds);
    if (!mounted) return;
    if (state.tumbuhan.id == id) {
      state = state.copyWith(completedSteps: steps);
    }
  }

  void goToStep(TumbuhanStep step) {
    state = state.copyWith(step: step);
  }

  Future<void> markStepCompleted(TumbuhanStep step) async {
    if (step == TumbuhanStep.selesai) return;
    final updated = Set<TumbuhanStep>.from(state.completedSteps)..add(step);
    state = state.copyWith(completedSteps: updated);
    await TumbuhanStorage.markStepCompleted(
      state.tumbuhan.id,
      step.name,
      prefs: _prefs,
    );
    if (!mounted) return;

    if (state.areAllStepsCompleted) {
      await finishTumbuhan();
    }
  }

  void nextStep() {
    // 1. Catat langkah saat ini sebagai selesai
    if (state.step != TumbuhanStep.selesai) {
      markStepCompleted(state.step);
    }

    // 2. Jika seluruh langkah kini sudah selesai, langsung tuntaskan
    if (state.areAllStepsCompleted) {
      finishTumbuhan();
      return;
    }

    // 3. Jika belum, berpindah ke langkah berikutnya
    switch (state.step) {
      case TumbuhanStep.susunKata:
        state = state.copyWith(step: TumbuhanStep.menulis);
        break;
      case TumbuhanStep.menulis:
        state = state.copyWith(step: TumbuhanStep.berhitung);
        break;
      case TumbuhanStep.berhitung:
        state = state.copyWith(step: TumbuhanStep.mewarnai);
        break;
      case TumbuhanStep.mewarnai:
        state = state.copyWith(step: TumbuhanStep.selesai);
        break;
      case TumbuhanStep.selesai:
        break;
    }
  }

  // Mewarnai zone helper
  void colorZone(String zoneId, int colorValue) {
    final newColored = Map<String, int>.from(state.coloredZones);
    newColored[zoneId] = colorValue;
    state = state.copyWith(coloredZones: newColored);
  }

  // Berhitung helpers
  void putInBasket1() {
    if (state.remainingOnTree > 0) {
      state = state.copyWith(
        inBasket1: state.inBasket1 + 1,
        remainingOnTree: state.remainingOnTree - 1,
      );
    }
  }

  void returnFromBasket1() {
    if (state.inBasket1 > 0) {
      state = state.copyWith(
        inBasket1: state.inBasket1 - 1,
        remainingOnTree: state.remainingOnTree + 1,
      );
    }
  }

  void putInBasket2() {
    if (state.remainingOnTree > 0) {
      state = state.copyWith(
        inBasket2: state.inBasket2 + 1,
        remainingOnTree: state.remainingOnTree - 1,
      );
    }
  }

  void returnFromBasket2() {
    if (state.inBasket2 > 0) {
      state = state.copyWith(
        inBasket2: state.inBasket2 - 1,
        remainingOnTree: state.remainingOnTree + 1,
      );
    }
  }

  /// Set nilai keranjang secara langsung dari Flame game (sinkronisasi absolut)
  void setBasketsDirectly(int basket1, int basket2, int totalOnTree) {
    final totalPicked = basket1 + basket2;
    final remaining = (totalOnTree - totalPicked).clamp(0, totalOnTree);
    state = state.copyWith(
      inBasket1: basket1,
      inBasket2: basket2,
      remainingOnTree: remaining,
    );
  }

  Future<void> finishTumbuhan() async {
    await TumbuhanStorage.markCompleted(state.tumbuhan.id, prefs: _prefs);
    if (!mounted) return;
    final updatedCompleted = Set<String>.from(state.completedTumbuhanIds)
      ..add(state.tumbuhan.id);
    final allSteps = Set<TumbuhanStep>.from(state.completedSteps)
      ..addAll([
        TumbuhanStep.susunKata,
        TumbuhanStep.menulis,
        TumbuhanStep.berhitung,
        TumbuhanStep.mewarnai,
      ]);
    state = state.copyWith(
      step: TumbuhanStep.selesai,
      completedTumbuhanIds: updatedCompleted,
      completedSteps: allSteps,
    );
  }
}

final tumbuhanProvider =
    StateNotifierProvider<TumbuhanNotifier, TumbuhanSessionState>((ref) {
  final prefs = ref.watch(optionalSharedPreferencesProvider);
  return TumbuhanNotifier(prefs);
});
