import 'package:flutter/material.dart';
import '../models/tube_model.dart';

class TubeWidget extends StatelessWidget {
  final TubeModel tube;
  final bool isSelected;
  final VoidCallback onTap;

  const TubeWidget({
    super.key,
    required this.tube,
    required this.isSelected,
    required this.onTap,
  });

  bool get _isCompletedTube {
    if (tube.layers.length < tube.capacity) return false;
    final firstColor = tube.layers.first;
    return tube.layers.every((c) => c == firstColor);
  }

  Color _lighten(Color color, [double amount = 0.16]) {
    final hsl = HSLColor.fromColor(color);
    final lightness = (hsl.lightness + amount).clamp(0.0, 1.0);
    return hsl.withLightness(lightness).toColor();
  }

  Color _darken(Color color, [double amount = 0.14]) {
    final hsl = HSLColor.fromColor(color);
    final lightness = (hsl.lightness - amount).clamp(0.0, 1.0);
    return hsl.withLightness(lightness).toColor();
  }

  @override
  Widget build(BuildContext context) {
    const double tubeWidth = 58;
    const double layerHeight = 34;
    final double tubeHeight = tube.capacity * layerHeight + 14;

    final Color borderColor = isSelected
        ? Colors.amberAccent
        : (_isCompletedTube
        ? Colors.greenAccent.withValues(alpha: 0.85)
        : Colors.white.withValues(alpha: 0.45));

    final List<BoxShadow> tubeShadows = [
      if (isSelected)
        BoxShadow(
          color: Colors.amberAccent.withValues(alpha: 0.38),
          blurRadius: 14,
          spreadRadius: 1,
        )
      else if (_isCompletedTube)
        BoxShadow(
          color: Colors.greenAccent.withValues(alpha: 0.24),
          blurRadius: 12,
          spreadRadius: 1,
        )
      else
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.35),
          blurRadius: 8,
          offset: const Offset(0, 4),
        ),
    ];

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0, isSelected ? -14 : 0, 0),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        child: Container(
          width: tubeWidth,
          height: tubeHeight,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.white.withValues(alpha: 0.10),
                Colors.white.withValues(alpha: 0.04),
              ],
            ),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(12),
              topRight: Radius.circular(12),
              bottomLeft: Radius.circular(29),
              bottomRight: Radius.circular(29),
            ),
            border: Border.all(
              color: borderColor,
              width: isSelected ? 2.8 : 2.0,
            ),
            boxShadow: tubeShadows,
          ),
          child: ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(10),
              topRight: Radius.circular(10),
              bottomLeft: Radius.circular(27),
              bottomRight: Radius.circular(27),
            ),
            child: Stack(
              children: [
                // কালার লেয়ারগুলো নিচ থেকে ওপরে সাজানো
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(tube.capacity, (slotIndex) {
                      final int layerIndexFromBottom =
                          tube.capacity - 1 - slotIndex;
                      final bool hasColor =
                          layerIndexFromBottom < tube.layers.length;
                      final Color? baseColor =
                      hasColor ? tube.layers[layerIndexFromBottom] : null;

                      if (baseColor == null) {
                        return const SizedBox(
                          width: double.infinity,
                          height: layerHeight,
                        );
                      }

                      final bool isTopOfStack =
                          layerIndexFromBottom == tube.layers.length - 1;

                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        width: double.infinity,
                        height: layerHeight,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              _darken(baseColor, 0.08),
                              _lighten(baseColor, 0.12),
                              baseColor,
                              _darken(baseColor, 0.12),
                            ],
                          ),
                          border: Border(
                            top: isTopOfStack
                                ? BorderSide(
                              color: _lighten(baseColor, 0.28),
                              width: 1.5,
                            )
                                : BorderSide(
                              color: Colors.black.withValues(alpha: 0.12),
                              width: 0.8,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),

                // গ্লাসের বাম পাশের রিফ্লেকশন স্ট্রিপ
                Positioned(
                  left: 7,
                  top: 8,
                  bottom: 12,
                  width: 5,
                  child: IgnorePointer(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.white.withValues(alpha: 0.34),
                            Colors.white.withValues(alpha: 0.10),
                            Colors.white.withValues(alpha: 0.22),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // টিউবের ওপরের গ্লাস হাইলাইট লাইন
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 6,
                  child: IgnorePointer(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}