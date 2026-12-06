import 'package:flutter/material.dart';
import '../models/level_model.dart';
import '../models/tube_model.dart';

class GameController extends ChangeNotifier {
  final LevelModel level;
  late List<TubeModel> tubes;
  final List<List<TubeModel>> _undoHistory = [];

  int? selectedTubeIndex;
  int moveCount = 0;
  bool isWon = false;

  GameController({required this.level}) {
    _loadLevel();
  }

  void _loadLevel() {
    tubes = level.tubes.map((t) => t.copy()).toList();
    _undoHistory.clear();
    selectedTubeIndex = null;
    moveCount = 0;
    isWon = false;
    notifyListeners();
  }

  List<TubeModel> _cloneTubes(List<TubeModel> source) {
    return source.map((t) => t.copy()).toList();
  }

  void onTubeTap(int index) {
    if (isWon) return;

    if (selectedTubeIndex == null) {
      if (!tubes[index].isEmpty && !tubes[index].isCompleted) {
        selectedTubeIndex = index;
        notifyListeners();
      }
      return;
    }

    if (selectedTubeIndex == index) {
      selectedTubeIndex = null;
      notifyListeners();
      return;
    }

    final int fromIndex = selectedTubeIndex!;
    if (canPour(fromIndex, index)) {
      _pour(fromIndex, index);
      selectedTubeIndex = null;
      _checkWin();
    } else {
      if (!tubes[index].isEmpty && !tubes[index].isCompleted) {
        selectedTubeIndex = index;
      } else {
        selectedTubeIndex = null;
      }
    }

    notifyListeners();
  }

  bool canPour(int fromIndex, int toIndex) {
    if (fromIndex == toIndex) return false;
    final TubeModel fromTube = tubes[fromIndex];
    final TubeModel toTube = tubes[toIndex];

    if (fromTube.isEmpty || toTube.isFull) return false;
    if (toTube.isEmpty) return true;

    return fromTube.topColor == toTube.topColor;
  }

  void _pour(int fromIndex, int toIndex) {
    final TubeModel fromTube = tubes[fromIndex];
    final TubeModel toTube = tubes[toIndex];

    final Color? movingColor = fromTube.topColor;
    if (movingColor == null) return;

    _undoHistory.add(_cloneTubes(tubes));

    final int transferableCount = fromTube.topColorCount;
    final int allowedCount = toTube.availableSpace;
    final int actualMoveCount =
    transferableCount < allowedCount ? transferableCount : allowedCount;

    for (int i = 0; i < actualMoveCount; i++) {
      fromTube.layers.removeLast();
      toTube.layers.add(movingColor);
    }

    moveCount++;
  }

  void undo() {
    if (_undoHistory.isEmpty || isWon) return;
    tubes = _undoHistory.removeLast();
    selectedTubeIndex = null;
    moveCount = moveCount > 0 ? moveCount - 1 : 0;
    notifyListeners();
  }

  bool get canUndo => _undoHistory.isNotEmpty && !isWon;

  void restartLevel() {
    _loadLevel();
  }

  void addExtraEmptyTube() {
    if (isWon) return;
    _undoHistory.add(_cloneTubes(tubes));
    tubes.add(TubeModel(layers: []));
    notifyListeners();
  }

  void _checkWin() {
    final bool allValid = tubes.every((tube) => tube.isCompleted);
    final bool hasAnyFilledTube = tubes.any((tube) => !tube.isEmpty);
    if (allValid && hasAnyFilledTube) {
      isWon = true;
    }
  }
}