import 'tube_model.dart';

class LevelModel {
  final int levelNumber;
  final List<TubeModel> tubes;
  final int rewardCoins;

  const LevelModel({
    required this.levelNumber,
    required this.tubes,
    this.rewardCoins = 20,
  });
}