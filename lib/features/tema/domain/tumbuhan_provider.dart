import 'package:flutter_riverpod/flutter_riverpod.dart';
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
    this.isLoading = false,
    this.coloredZones = const {},
    this.inBasket1 = 0,
    this.inBasket2 = 0,
    this.remainingOnTree = 0,
  });

  bool get isCompleted => completedTumbuhanIds.contains(tumbuhan.id);

  TumbuhanSessionState copyWith({
    TumbuhanModel? tumbuhan,
    TumbuhanStep? step,
    Set<String>? completedTumbuhanIds,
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
      isLoading: isLoading ?? this.isLoading,
      coloredZones: coloredZones ?? this.coloredZones,
      inBasket1: inBasket1 ?? this.inBasket1,
      inBasket2: inBasket2 ?? this.inBasket2,
      remainingOnTree: remainingOnTree ?? this.remainingOnTree,
    );
  }
}

class TumbuhanNotifier extends StateNotifier<TumbuhanSessionState> {
  TumbuhanNotifier()
      : super(
          TumbuhanSessionState(
            tumbuhan: TumbuhanData.listTumbuhan.first,
            remainingOnTree: TumbuhanData.listTumbuhan.first.totalItemDipohon,
          ),
        ) {
    loadCompletedBadges();
  }

  Future<void> loadCompletedBadges() async {
    final completed = await TumbuhanStorage.getCompletedTumbuhan();
    state = state.copyWith(completedTumbuhanIds: completed);
  }

  void startTumbuhan(String id) {
    final tumbuhan = TemaDataRepository.getItemById(id);
    state = TumbuhanSessionState(
      tumbuhan: tumbuhan,
      step: TumbuhanStep.susunKata,
      completedTumbuhanIds: state.completedTumbuhanIds,
      coloredZones: const {},
      inBasket1: 0,
      inBasket2: 0,
      remainingOnTree: tumbuhan.totalItemDipohon,
    );
  }

  /// Mulai item dari tema MANAPUN (Tumbuhan / Diriku / Lingkunganku / Binatang)
  /// Cocok dipakai oleh select screen tema selain Tumbuhan.
  void startItem(TumbuhanModel item) {
    state = TumbuhanSessionState(
      tumbuhan: item,
      step: TumbuhanStep.susunKata,
      completedTumbuhanIds: state.completedTumbuhanIds,
      coloredZones: const {},
      inBasket1: 0,
      inBasket2: 0,
      remainingOnTree: item.totalItemDipohon,
    );
  }

  void goToStep(TumbuhanStep step) {
    state = state.copyWith(step: step);
  }

  void nextStep() {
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
        finishTumbuhan();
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
    await TumbuhanStorage.markCompleted(state.tumbuhan.id);
    final updatedCompleted = Set<String>.from(state.completedTumbuhanIds)
      ..add(state.tumbuhan.id);
    state = state.copyWith(
      step: TumbuhanStep.selesai,
      completedTumbuhanIds: updatedCompleted,
    );
  }
}

final tumbuhanProvider =
    StateNotifierProvider<TumbuhanNotifier, TumbuhanSessionState>((ref) {
  return TumbuhanNotifier();
});
