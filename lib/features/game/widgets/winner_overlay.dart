import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/neon_painters.dart';
import '../logic/game_controller.dart';

class WinnerOverlay extends StatelessWidget {
  final PlayerSymbol winner;
  final GameMode mode;
  final VoidCallback onPlayAgain;
  final VoidCallback onRestart;

  const WinnerOverlay({
    super.key,
    required this.winner,
    required this.mode,
    required this.onPlayAgain,
    required this.onRestart,
  });

  String get _headline {
    if (winner == PlayerSymbol.x) return 'PLAYER 1\nWINS!';
    if (winner == PlayerSymbol.o) {
      return mode == GameMode.pvAi ? 'AI BOT\nWINS!' : 'PLAYER 2\nWINS!';
    }
    return "IT'S A\nDRAW!";
  }

  Color get _accentColor {
    if (winner == PlayerSymbol.x) return NeonColors.neonPink;
    if (winner == PlayerSymbol.o) return NeonColors.neonCyan;
    return Colors.amberAccent;
  }

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
      child: Container(
        color: Colors.black.withValues(alpha: 0.45),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.85, end: 1.0),
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutBack,
          builder: (_, scale, child) =>
              Transform.scale(scale: scale, child: child),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            decoration: BoxDecoration(
              color: NeonColors.cardGlass.withValues(alpha: 0.82),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.28),
                width: 1.5,
              ),
              boxShadow: AppTheme.neonGlow(_accentColor, intensity: 0.65),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomPaint(
                  size: const Size(84, 84),
                  painter: NeonTrophyPainter(
                    primaryColor: NeonColors.neonCyan,
                    secondaryColor: NeonColors.neonPink,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  _headline,
                  textAlign: TextAlign.center,
                  style: AppTheme.neonTextStyle(
                    fontSize: 24,
                    glowColor: _accentColor,
                    letterSpacing: 2.2,
                  ),
                ),
                const SizedBox(height: 28),

                // Primary Glowing Button: PLAY AGAIN
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: onPlayAgain,
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          NeonColors.neonCyan.withValues(alpha: 0.24),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: const BorderSide(
                            color: NeonColors.neonCyan, width: 2),
                      ),
                      elevation: 12,
                      shadowColor: NeonColors.neonCyan,
                    ),
                    child: Text(
                      'PLAY AGAIN',
                      style: AppTheme.neonTextStyle(
                        fontSize: 15,
                        glowColor: NeonColors.neonCyan,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Secondary Button: RESTART
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: onRestart,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white70,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.35),
                          width: 1.4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'RESTART',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2.2,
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