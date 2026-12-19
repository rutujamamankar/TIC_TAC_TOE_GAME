import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/widgets/neon_painters.dart';
import '../logic/game_controller.dart';
import '../widgets/winner_overlay.dart';

class GameplayScreen extends StatefulWidget {
  final GameMode mode;
  final AiDifficulty aiDifficulty;

  const GameplayScreen({
    super.key,
    required this.mode,
    this.aiDifficulty = AiDifficulty.unbeatable,
  });

  @override
  State<GameplayScreen> createState() => _GameplayScreenState();
}

class _GameplayScreenState extends State<GameplayScreen>
    with SingleTickerProviderStateMixin {
  late final GameController _controller;
  late final AnimationController _winLineController;
  bool _showResultModal = false;

  @override
  void initState() {
    super.initState();
    _controller = GameController(
      mode: widget.mode,
      aiDifficulty: widget.aiDifficulty,
    )..addListener(_onGameStateChanged);

    _winLineController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
  }

  void _onGameStateChanged() {
    if (!mounted) return;
    setState(() {});

    if (_controller.isGameOver && !_showResultModal) {
      if (_controller.winner != PlayerSymbol.none) {
        _winLineController.forward(from: 0);
      }
      Future.delayed(const Duration(milliseconds: 850), () {
        if (mounted && _controller.isGameOver) {
          setState(() => _showResultModal = true);
        }
      });
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onGameStateChanged);
    _controller.dispose();
    _winLineController.dispose();
    super.dispose();
  }

  void _handlePlayAgain() {
    _winLineController.reset();
    setState(() => _showResultModal = false);
    _controller.playAgain();
  }

  void _handleRestartMatch() {
    _winLineController.reset();
    setState(() => _showResultModal = false);
    _controller.restartMatch();
  }

  void _showPauseDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: NeonColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: NeonColors.neonCyan, width: 1.5),
        ),
        title: Text(
          'GAME PAUSED',
          textAlign: TextAlign.center,
          style: AppTheme.neonTextStyle(
            fontSize: 18,
            glowColor: NeonColors.neonCyan,
          ),
        ),
        actionsAlignment: MainAxisAlignment.spaceEvenly,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('RESUME',
                style: TextStyle(color: NeonColors.neonCyan)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _handleRestartMatch();
            },
            child: const Text('RESTART',
                style: TextStyle(color: NeonColors.neonPink)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child:
                const Text('EXIT', style: TextStyle(color: Colors.white70)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isXTurn = _controller.currentTurn == PlayerSymbol.x;
    final turnColor = isXTurn ? NeonColors.neonPink : NeonColors.neonCyan;
    final turnLabel = isXTurn
        ? "PLAYER 1'S\nTURN"
        : (widget.mode == GameMode.pvAi
            ? (_controller.isAiThinking ? "AI BOT\nTHINKING..." : "AI BOT'S\nTURN")
            : "PLAYER 2'S\nTURN");

    return Scaffold(
      body: Stack(
        children: [
          ResponsiveFrame(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // 1. Top Turn Indicator Banner
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  decoration: BoxDecoration(
                    color: NeonColors.cardGlass.withValues(alpha: 0.75),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: turnColor.withValues(alpha: 0.65),
                      width: 1.5,
                    ),
                    boxShadow: AppTheme.neonGlow(turnColor, intensity: 0.45),
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 44,
                        height: 44,
                        child: CustomPaint(
                          painter: isXTurn
                              ? NeonXPainter(strokeWidth: 5)
                              : NeonOPainter(strokeWidth: 5),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          turnLabel,
                          style: AppTheme.neonTextStyle(
                            fontSize: 17,
                            glowColor: turnColor,
                            textColor: isXTurn
                                ? const Color(0xFFFF8BB8)
                                : const Color(0xFF9DFBFF),
                            letterSpacing: 1.8,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // 2. Responsive 3x3 Neon Board with Animated Winning Line
                AspectRatio(
                  aspectRatio: 1,
                  child: Container(
                    decoration: BoxDecoration(
                      color: NeonColors.surface.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: NeonColors.neonCyan,
                        width: 2.4,
                      ),
                      boxShadow: AppTheme.neonGlow(
                        NeonColors.neonCyan,
                        intensity: 0.65,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: Stack(
                        children: [
                          GridView.builder(
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: 9,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                            ),
                            itemBuilder: (context, index) {
                              final symbol = _controller.board[index];
                              final isWinningCell =
                                  _controller.winningLine.contains(index);
                              final row = index ~/ 3;
                              final col = index % 3;

                              return GestureDetector(
                                onTap: () async {
                                  final moved =
                                      await _controller.makeMove(index);
                                  if (moved && _controller.soundEnabled) {
                                    HapticFeedback.lightImpact();
                                  }
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 250),
                                  decoration: BoxDecoration(
                                    color: isWinningCell
                                        ? NeonColors.neonPink
                                            .withValues(alpha: 0.14)
                                        : Colors.transparent,
                                    border: Border(
                                      right: col < 2
                                          ? BorderSide(
                                              color: NeonColors.neonCyan
                                                  .withValues(alpha: 0.55),
                                              width: 1.6)
                                          : BorderSide.none,
                                      bottom: row < 2
                                          ? BorderSide(
                                              color: NeonColors.neonCyan
                                                  .withValues(alpha: 0.55),
                                              width: 1.6)
                                          : BorderSide.none,
                                    ),
                                  ),
                                  child: Center(
                                    child: symbol == PlayerSymbol.none
                                        ? const SizedBox.shrink()
                                        : TweenAnimationBuilder<double>(
                                            tween: Tween(begin: 0.0, end: 1.0),
                                            duration: const Duration(
                                                milliseconds: 280),
                                            builder: (_, value, _) {
                                              return CustomPaint(
                                                size: const Size(74, 74),
                                                painter:
                                                    symbol == PlayerSymbol.x
                                                        ? NeonXPainter(
                                                            progress: value,
                                                            strokeWidth: 6.5,
                                                          )
                                                        : NeonOPainter(
                                                            progress: value,
                                                            strokeWidth: 6.5,
                                                          ),
                                              );
                                            },
                                          ),
                                  ),
                                ),
                              );
                            },
                          ),

                          // Winning Strike-Through Laser Line
                          if (_controller.winningLine.isNotEmpty)
                            IgnorePointer(
                              child: AnimatedBuilder(
                                animation: _winLineController,
                                builder: (_, _) {
                                  return CustomPaint(
                                    size: Size.infinite,
                                    painter: WinningLinePainter(
                                      winningIndices: _controller.winningLine,
                                      progress: _winLineController.value,
                                      color: _controller.winner ==
                                              PlayerSymbol.x
                                          ? NeonColors.neonPink
                                          : NeonColors.neonCyan,
                                    ),
                                  );
                                },
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),

                // 3. Bottom Control Bar (Pause, Sound Toggle, Scoreboard)
                Row(
                  children: [
                    _HudIconButton(
                      icon: Icons.pause_rounded,
                      onTap: _showPauseDialog,
                    ),
                    const SizedBox(width: 12),
                    _HudIconButton(
                      icon: _controller.soundEnabled
                          ? Icons.volume_up_rounded
                          : Icons.volume_off_rounded,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        _controller.toggleSound();
                      },
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 10),
                      decoration: BoxDecoration(
                        color: NeonColors.cardGlass.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: NeonColors.neonCyan.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'SCORE',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2,
                              color: Colors.white70,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Text(
                                '${_controller.scoreX}',
                                style: AppTheme.neonTextStyle(
                                  fontSize: 15,
                                  glowColor: NeonColors.neonCyan,
                                  textColor: NeonColors.neonCyan,
                                ),
                              ),
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 10),
                                child: Text('|',
                                    style: TextStyle(color: Colors.white24)),
                              ),
                              Text(
                                '${_controller.scoreO}',
                                style: AppTheme.neonTextStyle(
                                  fontSize: 15,
                                  glowColor: NeonColors.neonPink,
                                  textColor: NeonColors.neonPink,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Screen 4: Frosted Winner Result Overlay
          if (_showResultModal)
            WinnerOverlay(
              winner: _controller.winner,
              mode: widget.mode,
              onPlayAgain: _handlePlayAgain,
              onRestart: _handleRestartMatch,
            ),
        ],
      ),
    );
  }
}

class _HudIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _HudIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: NeonColors.cardGlass.withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: NeonColors.neonCyan.withValues(alpha: 0.45),
          ),
        ),
        child: Icon(icon, color: const Color(0xFFBDFBFF), size: 22),
      ),
    );
  }
}