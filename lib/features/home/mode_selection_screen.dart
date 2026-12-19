import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/neon_painters.dart';
import '../game/logic/game_controller.dart';
import '../game/screens/gameplay_screen.dart';

class ModeSelectionScreen extends StatefulWidget {
  const ModeSelectionScreen({super.key});

  @override
  State<ModeSelectionScreen> createState() => _ModeSelectionScreenState();
}

class _ModeSelectionScreenState extends State<ModeSelectionScreen> {
  AiDifficulty _selectedDifficulty = AiDifficulty.unbeatable;

  void _startGame(GameMode mode) {
    HapticFeedback.selectionClick();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => GameplayScreen(
          mode: mode,
          aiDifficulty: _selectedDifficulty,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ResponsiveFrame(
        child: Column(
          children: [
            // Top Back Navigation + Header
            Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back_ios_new_rounded,
                      color: NeonColors.neonCyan, size: 20),
                ),
                const Spacer(),
              ],
            ),
            Text(
              'SELECT\nGAME MODE',
              textAlign: TextAlign.center,
              style: AppTheme.neonTextStyle(
                fontSize: 26,
                glowColor: NeonColors.neonCyan,
                textColor: const Color(0xFFBDFBFF),
                letterSpacing: 2.5,
              ),
            ),
            const SizedBox(height: 28),

            // Card 1: Player vs Player
            Expanded(
              child: _ModeSelectionCard(
                title: 'PLAYER VS PLAYER',
                primaryBorder: NeonColors.neonPink,
                secondaryBorder: NeonColors.neonCyan,
                leftIcon: CustomPaint(
                  size: const Size(64, 64),
                  painter: NeonPlayerIconPainter(color: NeonColors.neonPink),
                ),
                rightIcon: CustomPaint(
                  size: const Size(64, 64),
                  painter: NeonPlayerIconPainter(color: NeonColors.neonCyan),
                ),
                onSelect: () => _startGame(GameMode.pvp),
              ),
            ),

            const SizedBox(height: 22),

            // Card 2: Player vs AI
            Expanded(
              child: _ModeSelectionCard(
                title: 'PLAYER VS AI',
                primaryBorder: NeonColors.neonCyan,
                secondaryBorder: NeonColors.neonCyan,
                leftIcon: CustomPaint(
                  size: const Size(64, 64),
                  painter: NeonPlayerIconPainter(color: NeonColors.neonCyan),
                ),
                rightIcon: CustomPaint(
                  size: const Size(64, 64),
                  painter: NeonAiChipPainter(color: NeonColors.neonCyan),
                ),
                subtitleWidget: _DifficultySelector(
                  selected: _selectedDifficulty,
                  onChanged: (val) => setState(() => _selectedDifficulty = val),
                ),
                onSelect: () => _startGame(GameMode.pvAi),
              ),
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _ModeSelectionCard extends StatefulWidget {
  final String title;
  final Color primaryBorder;
  final Color secondaryBorder;
  final Widget leftIcon;
  final Widget rightIcon;
  final Widget? subtitleWidget;
  final VoidCallback onSelect;

  const _ModeSelectionCard({
    required this.title,
    required this.primaryBorder,
    required this.secondaryBorder,
    required this.leftIcon,
    required this.rightIcon,
    required this.onSelect,
    this.subtitleWidget,
  });

  @override
  State<_ModeSelectionCard> createState() => _ModeSelectionCardState();
}

class _ModeSelectionCardState extends State<_ModeSelectionCard> {
  bool _isHoveredOrPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isHoveredOrPressed = true),
      onTapUp: (_) {
        setState(() => _isHoveredOrPressed = false);
        widget.onSelect();
      },
      onTapCancel: () => setState(() => _isHoveredOrPressed = false),
      child: AnimatedScale(
        scale: _isHoveredOrPressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 140),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                widget.primaryBorder.withValues(alpha: 0.16),
                NeonColors.cardGlass.withValues(alpha: 0.85),
                widget.secondaryBorder.withValues(alpha: 0.16),
              ],
            ),
            border: Border.all(
              color: widget.primaryBorder.withValues(alpha: 0.85),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.primaryBorder.withValues(alpha: 0.25),
                blurRadius: 18,
                offset: const Offset(-4, 0),
              ),
              BoxShadow(
                color: widget.secondaryBorder.withValues(alpha: 0.25),
                blurRadius: 18,
                offset: const Offset(4, 0),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.title,
                style: AppTheme.neonTextStyle(
                  fontSize: 15,
                  glowColor: widget.secondaryBorder,
                  letterSpacing: 1.8,
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  widget.leftIcon,
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Text(
                      'VS',
                      style: AppTheme.neonTextStyle(
                        fontSize: 16,
                        glowColor: Colors.white54,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                  widget.rightIcon,
                ],
              ),
              if (widget.subtitleWidget != null) widget.subtitleWidget!,
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 34, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: widget.secondaryBorder.withValues(alpha: 0.6),
                  ),
                ),
                child: const Text(
                  'SELECT',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2.2,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DifficultySelector extends StatelessWidget {
  final AiDifficulty selected;
  final ValueChanged<AiDifficulty> onChanged;

  const _DifficultySelector({
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: AiDifficulty.values.map((diff) {
        final active = diff == selected;
        return GestureDetector(
          onTap: () => onChanged(diff),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: active
                  ? NeonColors.neonCyan.withValues(alpha: 0.25)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: active ? NeonColors.neonCyan : Colors.white24,
              ),
            ),
            child: Text(
              diff == AiDifficulty.easy ? 'EASY' : 'PRO AI',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: active ? NeonColors.neonCyan : Colors.white60,
                letterSpacing: 1.2,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}