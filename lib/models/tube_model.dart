import 'package:flutter/material.dart';

class TubeModel {
  final List<Color> layers;
  final int capacity;

  TubeModel({
    required this.layers,
    this.capacity = 4,
  });

  bool get isEmpty => layers.isEmpty;

  bool get isFull => layers.length >= capacity;

  int get availableSpace => capacity - layers.length;

  Color? get topColor => layers.isEmpty ? null : layers.last;

  int get topColorCount {
    if (layers.isEmpty) return 0;
    final Color target = layers.last;
    int count = 0;
    for (int i = layers.length - 1; i >= 0; i--) {
      if (layers[i] == target) {
        count++;
      } else {
        break;
      }
    }
    return count;
  }

  bool get isCompleted {
    if (layers.isEmpty) return true;
    if (layers.length != capacity) return false;
    final Color firstColor = layers.first;
    return layers.every((color) => color == firstColor);
  }

  TubeModel copy() {
    return TubeModel(
      layers: List<Color>.from(layers),
      capacity: capacity,
    );
  }
}