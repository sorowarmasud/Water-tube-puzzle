import 'dart:math';
import 'package:flutter/material.dart';
import '../models/level_model.dart';
import '../models/tube_model.dart';

class LevelsData {
  static const Color red = Color(0xFFFF4D6D);
  static const Color blue = Color(0xFF3A86FF);
  static const Color green = Color(0xFF06D6A0);
  static const Color yellow = Color(0xFFFFBE0B);
  static const Color purple = Color(0xFF9B5DE5);
  static const Color orange = Color(0xFFFF7B00);
  static const Color cyan = Color(0xFF00BBF9);
  static const Color pink = Color(0xFFF15BB5);

  static const List<Color> _allColors = [
    red,
    blue,
    green,
    yellow,
    purple,
    orange,
    cyan,
    pink,
  ];

  /// নির্দিষ্ট লেভেল নম্বর অনুযায়ী ওই লেভেলে কোন রঙগুলো থাকবে তা নির্ধারণ করে
  static List<Color> getColorsForLevel(int levelNumber) {
    final int colorCount;
    if (levelNumber <= 2) {
      colorCount = 3; // red, blue, green
    } else if (levelNumber <= 4) {
      colorCount = 4; // + yellow
    } else if (levelNumber <= 7) {
      colorCount = 5; // + purple
    } else if (levelNumber <= 10) {
      colorCount = 6; // + orange
    } else if (levelNumber <= 13) {
      colorCount = 7; // + cyan
    } else {
      colorCount = 8; // + pink (সব ৮টি রঙ)
    }

    return _allColors.take(colorCount).toList();
  }

  static List<LevelModel> getLevels() {
    return List<LevelModel>.generate(50, (index) {
      final int levelNumber = index + 1;
      final List<Color> levelColors = getColorsForLevel(levelNumber);

      // প্রতিটি রঙ ঠিক ৪টি করে লেয়ার যুক্ত করা হচ্ছে
      final List<Color> layerPool = [];
      for (final color in levelColors) {
        for (int i = 0; i < 4; i++) {
          layerPool.add(color);
        }
      }

      // প্রতি লেভেলের জন্য নির্দিষ্ট seed দিয়ে শাফল
      final Random rng = Random(levelNumber * 9973 + 137);
      layerPool.shuffle(rng);

      List<List<Color>> splitIntoTubes(List<Color> source) {
        final List<List<Color>> groups = [];
        for (int i = 0; i < source.length; i += 4) {
          groups.add(List<Color>.from(source.sublist(i, i + 4)));
        }
        return groups;
      }

      bool hasAlreadySolvedTube(List<List<Color>> groups) {
        for (final g in groups) {
          if (g.length == 4 && g.every((c) => c == g.first)) {
            return true;
          }
        }
        return false;
      }

      var tubeLayers = splitIntoTubes(layerPool);
      int attempts = 0;
      while (hasAlreadySolvedTube(tubeLayers) && attempts < 25) {
        layerPool.shuffle(Random(levelNumber * 7919 + attempts * 31));
        tubeLayers = splitIntoTubes(layerPool);
        attempts++;
      }

      // প্রতি ৩টি লেভেলের ৩য় লেভেলে ১টি খালি টিউব, বাকিগুলোতে ২টি খালি টিউব
      final int emptyTubesCount = (levelNumber % 3 == 0) ? 1 : 2;

      final List<TubeModel> tubes = [
        for (final layers in tubeLayers) TubeModel(layers: layers),
        for (int e = 0; e < emptyTubesCount; e++) TubeModel(layers: []),
      ];

      final int rewardCoins = 15 + (levelNumber - 1) * 5;

      return LevelModel(
        levelNumber: levelNumber,
        rewardCoins: rewardCoins,
        tubes: tubes,
      );
    });
  }
}