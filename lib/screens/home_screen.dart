import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/levels_data.dart';
import '../models/level_model.dart';
import '../services/sound_service.dart';
import 'game_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const int _initialCoins = 50;

  int unlockedLevel = 1;
  int coins = _initialCoins;
  bool isLoading = true;

  final List<LevelModel> levels = LevelsData.getLevels();

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      unlockedLevel =
          (prefs.getInt('unlocked_level') ?? 1).clamp(1, levels.length);
      coins = prefs.getInt('coins') ?? _initialCoins;
      isLoading = false;
    });
  }

  Future<void> _saveProgress(int newUnlockedLevel, int newCoins) async {
    final prefs = await SharedPreferences.getInstance();
    final int clampedUnlocked = newUnlockedLevel.clamp(1, levels.length);
    await prefs.setInt('unlocked_level', clampedUnlocked);
    await prefs.setInt('coins', newCoins);
    setState(() {
      unlockedLevel = clampedUnlocked;
      coins = newCoins;
    });
  }

  Future<void> _toggleSound() async {
    await SoundService.instance.toggle();
    setState(() {});
  }

  Future<void> _resetProgress() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: const Text(
          'Reset Progress?',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'সব লেভেল ও কয়েন শুরুতে (Level 1 এবং 50 Coins) রিসেট হয়ে যাবে। আপনি কি নিশ্চিত?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _saveProgress(1, _initialCoins);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('প্রোগ্রেস রিসেট করা হয়েছে')),
      );
    }
  }

  Future<void> _openLevel(LevelModel level) async {
    if (level.levelNumber > unlockedLevel) return;

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GameScreen(
          level: level,
          currentCoins: coins,
        ),
      ),
    );

    if (result != null) {
      final int updatedCoins = result['coins'] as int? ?? coins;
      final bool completed = result['completed'] as bool? ?? false;

      int nextUnlocked = unlockedLevel;
      if (completed && level.levelNumber >= unlockedLevel) {
        nextUnlocked = (level.levelNumber + 1) <= levels.length
            ? level.levelNumber + 1
            : levels.length;
      }

      await _saveProgress(nextUnlocked, updatedCoins);
    } else {
      await _loadProgress();
    }
  }

  void _playCurrentLevel() {
    final int targetIndex = (unlockedLevel - 1).clamp(0, levels.length - 1);
    _openLevel(levels[targetIndex]);
  }

  Widget _buildHeroBanner() {
    final int completedCount = (unlockedLevel - 1).clamp(0, levels.length);
    final double progressRatio = completedCount / levels.length;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF1D4ED8),
            Color(0xFF6D28D9),
            Color(0xFF9333EA),
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6D28D9).withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'CURRENT CHALLENGE',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Level $unlockedLevel',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              ElevatedButton.icon(
                onPressed: _playCurrentLevel,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amberAccent,
                  foregroundColor: const Color(0xFF0F172A),
                  padding:
                  const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.play_arrow_rounded, size: 22),
                label: const Text(
                  'Play',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Completed: $completedCount / ${levels.length} Levels',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                '${(progressRatio * 100).round()}%',
                style: const TextStyle(
                  color: Colors.amberAccent,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progressRatio,
              minHeight: 8,
              backgroundColor: Colors.white.withValues(alpha: 0.2),
              valueColor:
              const AlwaysStoppedAnimation<Color>(Colors.greenAccent),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isSoundOn = SoundService.instance.isEnabled;

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Row(
          children: [
            Icon(Icons.water_drop_rounded, color: Colors.cyanAccent),
            SizedBox(width: 8),
            Text(
              'Color Water Sort',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 19),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(
              isSoundOn ? Icons.volume_up_rounded : Icons.volume_off_rounded,
              color: isSoundOn ? Colors.greenAccent : Colors.white54,
            ),
            tooltip: isSoundOn ? 'Sound Off' : 'Sound On',
            onPressed: _toggleSound,
          ),
          Container(
            margin: const EdgeInsets.symmetric(vertical: 10),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.amber.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.amberAccent.withValues(alpha: 0.55),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.monetization_on,
                  color: Colors.amberAccent,
                  size: 20,
                ),
                const SizedBox(width: 6),
                Text(
                  '$coins',
                  style: const TextStyle(
                    color: Colors.amberAccent,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white70),
            color: const Color(0xFF1E293B),
            onSelected: (value) {
              if (value == 'reset') {
                _resetProgress();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'reset',
                child: Row(
                  children: [
                    Icon(Icons.restart_alt, color: Colors.redAccent, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Reset Progress',
                      style: TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: _buildHeroBanner(),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(18, 10, 18, 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'All Levels',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '50 Stages',
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: levels.length,
              gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: 0.98,
              ),
              itemBuilder: (context, index) {
                final level = levels[index];
                final bool isUnlocked = level.levelNumber <= unlockedLevel;
                final bool isPassed = level.levelNumber < unlockedLevel;
                final bool isCurrent = level.levelNumber == unlockedLevel;

                final List<Color> cardGradient = isPassed
                    ? [const Color(0xFF065F46), const Color(0xFF064E3B)]
                    : isCurrent
                    ? [const Color(0xFF1E3A8A), const Color(0xFF1E293B)]
                    : isUnlocked
                    ? [
                  const Color(0xFF1E293B),
                  const Color(0xFF0F172A),
                ]
                    : [
                  const Color(0xFF0B1120),
                  const Color(0xFF090D16),
                ];

                final Color borderColor = isPassed
                    ? Colors.greenAccent.withValues(alpha: 0.75)
                    : isCurrent
                    ? Colors.amberAccent.withValues(alpha: 0.85)
                    : isUnlocked
                    ? Colors.blueAccent.withValues(alpha: 0.5)
                    : Colors.white12;

                return GestureDetector(
                  onTap: isUnlocked ? () => _openLevel(level) : null,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: cardGradient,
                      ),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: borderColor,
                        width: isCurrent ? 2.0 : 1.4,
                      ),
                      boxShadow: isCurrent
                          ? [
                        BoxShadow(
                          color: Colors.amberAccent
                              .withValues(alpha: 0.18),
                          blurRadius: 10,
                        ),
                      ]
                          : [],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (!isUnlocked) ...[
                          const Icon(
                            Icons.lock_rounded,
                            color: Colors.white30,
                            size: 26,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Level ${level.levelNumber}',
                            style: const TextStyle(
                              color: Colors.white38,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ] else ...[
                          Text(
                            'Level ${level.levelNumber}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Icon(
                            isPassed
                                ? Icons.check_circle_rounded
                                : Icons.play_arrow_rounded,
                            color: isPassed
                                ? Colors.greenAccent
                                : Colors.amberAccent,
                            size: 24,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '+${level.rewardCoins}',
                            style: const TextStyle(
                              color: Colors.amberAccent,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}