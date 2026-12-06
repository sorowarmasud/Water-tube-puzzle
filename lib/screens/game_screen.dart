import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/levels_data.dart';
import '../logic/game_controller.dart';
import '../models/level_model.dart';
import '../services/sound_service.dart';
import '../widgets/tube_widget.dart';

class GameScreen extends StatefulWidget {
  final LevelModel level;
  final int currentCoins;

  const GameScreen({
    super.key,
    required this.level,
    required this.currentCoins,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late GameController controller;
  late int coins;
  bool _winDialogShown = false;
  bool _anyLevelCompletedInSession = false;
  int _previousMoveCount = 0;

  @override
  void initState() {
    super.initState();
    coins = widget.currentCoins;
    controller = GameController(level: widget.level);
    _previousMoveCount = controller.moveCount;
    controller.addListener(_onGameStateChanged);
  }

  Future<void> _persistProgressOnWin(int updatedCoins) async {
    final prefs = await SharedPreferences.getInstance();
    final int currentUnlocked = prefs.getInt('unlocked_level') ?? 1;
    final int totalLevels = LevelsData.getLevels().length;

    int nextUnlocked = currentUnlocked;
    if (widget.level.levelNumber >= currentUnlocked) {
      nextUnlocked = (widget.level.levelNumber + 1) <= totalLevels
          ? widget.level.levelNumber + 1
          : totalLevels;
    }

    await prefs.setInt('unlocked_level', nextUnlocked);
    await prefs.setInt('coins', updatedCoins);
  }

  void _onGameStateChanged() {
    final bool moveOccurred = controller.moveCount > _previousMoveCount;
    _previousMoveCount = controller.moveCount;

    if (controller.isWon && !_winDialogShown) {
      _winDialogShown = true;
      _anyLevelCompletedInSession = true;
      coins += widget.level.rewardCoins;
      _persistProgressOnWin(coins);
      SoundService.instance.playWin();

      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showWinDialog();
      });
    } else if (moveOccurred) {
      SoundService.instance.playPour();
    }

    setState(() {});
  }

  void _handleTubeTap(int index) {
    final int? prevSelected = controller.selectedTubeIndex;
    controller.onTubeTap(index);

    // নতুন কোনো টিউব সিলেক্ট হলে select সাউন্ড বাজবে
    if (!controller.isWon &&
        controller.moveCount == _previousMoveCount &&
        controller.selectedTubeIndex != null &&
        controller.selectedTubeIndex != prevSelected) {
      SoundService.instance.playSelect();
    }
  }

  Future<void> _toggleSound() async {
    await SoundService.instance.toggle();
    setState(() {});
  }

  void _buyExtraTube() {
    const int cost = 25;
    if (coins < cost) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('পর্যাপ্ত কয়েন নেই (২৫ কয়েন প্রয়োজন)')),
      );
      return;
    }
    setState(() {
      coins -= cost;
    });
    controller.addExtraEmptyTube();
  }

  void _goToNextLevel() {
    final allLevels = LevelsData.getLevels();
    final int nextIndex = widget.level.levelNumber;
    if (nextIndex >= allLevels.length) {
      Navigator.pop(context, {
        'completed': true,
        'coins': coins,
      });
      return;
    }

    final LevelModel nextLevel = allLevels[nextIndex];
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => GameScreen(
          level: nextLevel,
          currentCoins: coins,
        ),
      ),
    );
  }

  void _exitToHome() {
    Navigator.pop(context, {
      'completed': _anyLevelCompletedInSession || controller.isWon,
      'coins': coins,
    });
  }

  void _showWinDialog() {
    final bool hasNextLevel =
        widget.level.levelNumber < LevelsData.getLevels().length;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(
            color: Colors.greenAccent.withValues(alpha: 0.5),
            width: 1.5,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.greenAccent.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.emoji_events_rounded,
                  color: Colors.amberAccent,
                  size: 44,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Level ${widget.level.levelNumber} Cleared!',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'মোট মুভ: ${controller.moveCount}',
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const SizedBox(height: 16),
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.amber.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: Colors.amberAccent.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.monetization_on,
                        color: Colors.amberAccent, size: 22),
                    const SizedBox(width: 8),
                    Text(
                      '+${widget.level.rewardCoins} কয়েন',
                      style: const TextStyle(
                        color: Colors.amberAccent,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.greenAccent,
                    foregroundColor: const Color(0xFF0F172A),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () {
                    Navigator.pop(ctx);
                    if (hasNextLevel) {
                      _goToNextLevel();
                    } else {
                      _exitToHome();
                    }
                  },
                  child: Text(
                    hasNextLevel ? 'Next Level' : 'Back to Levels',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  _exitToHome();
                },
                child: const Text(
                  'Home',
                  style: TextStyle(color: Colors.white70),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    controller.removeListener(_onGameStateChanged);
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isSoundOn = SoundService.instance.isEnabled;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _exitToHome();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF0F172A),
        appBar: AppBar(
          backgroundColor: const Color(0xFF1E293B),
          foregroundColor: Colors.white,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: _exitToHome,
          ),
          title: Text('Level ${widget.level.levelNumber}'),
          actions: [
            IconButton(
              icon: Icon(
                isSoundOn ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                color: isSoundOn ? Colors.greenAccent : Colors.white54,
              ),
              tooltip: isSoundOn ? 'Sound Off' : 'Sound On',
              onPressed: _toggleSound,
            ),
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Text(
                  'Coins: $coins',
                  style: const TextStyle(
                    color: Colors.amberAccent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            const SizedBox(height: 16),
            Text(
              'Moves: ${controller.moveCount}',
              style: const TextStyle(color: Colors.white70, fontSize: 16),
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 18,
                    runSpacing: 28,
                    children: List.generate(controller.tubes.length, (index) {
                      return TubeWidget(
                        tube: controller.tubes[index],
                        isSelected: controller.selectedTubeIndex == index,
                        onTap: () => _handleTubeTap(index),
                      );
                    }),
                  ),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
              color: const Color(0xFF1E293B),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _ActionButton(
                    icon: Icons.undo,
                    label: 'Undo',
                    onTap: controller.canUndo ? controller.undo : null,
                  ),
                  _ActionButton(
                    icon: Icons.refresh,
                    label: 'Restart',
                    onTap: () {
                      _winDialogShown = false;
                      controller.restartLevel();
                      _previousMoveCount = controller.moveCount;
                    },
                  ),
                  _ActionButton(
                    icon: Icons.add_box_outlined,
                    label: '+Tube (25)',
                    onTap: _buyExtraTube,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool enabled = onTap != null;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Opacity(
        opacity: enabled ? 1.0 : 0.4,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: Colors.white, size: 24),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}