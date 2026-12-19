// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import '../../core/theme/app_theme.dart';
// import '../../core/utils/responsive.dart';
// import '../../core/widgets/neon_painters.dart';
// import '../home/mode_selection_screen.dart';

// class SplashScreen extends StatefulWidget {
//   const SplashScreen({super.key});

//   @override
//   State<SplashScreen> createState() => _SplashScreenState();
// }

// class _SplashScreenState extends State<SplashScreen>
//     with TickerProviderStateMixin {
//   late final AnimationController _orbitController;
//   late final AnimationController _entranceController;
//   late final Animation<double> _scaleAnim;
//   late final Animation<double> _fadeAnim;

//   @override
//   void initState() {
//     super.initState();
//     _orbitController = AnimationController(
//       vsync: this,
//       duration: const Duration(seconds: 10),
//     )..repeat();

//     _entranceController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 1100),
//     )..forward();

//     _scaleAnim = CurvedAnimation(
//       parent: _entranceController,
//       curve: Curves.easeOutBack,
//     );
//     _fadeAnim = CurvedAnimation(
//       parent: _entranceController,
//       curve: Curves.easeIn,
//     );
//   }

//   @override
//   void dispose() {
//     _orbitController.dispose();
//     _entranceController.dispose();
//     super.dispose();
//   }

//   void _navigateToHome() {
//     HapticFeedback.mediumImpact();
//     Navigator.of(context).push(
//       PageRouteBuilder(
//         transitionDuration: const Duration(milliseconds: 450),
//         pageBuilder: (_, _, _) => const ModeSelectionScreen(),
//         transitionsBuilder: (_, animation, _, child) {
//           return FadeTransition(
//             opacity: animation,
//             child: SlideTransition(
//               position: Tween<Offset>(
//                 begin: const Offset(0.08, 0),
//                 end: Offset.zero,
//               ).animate(CurvedAnimation(
//                 parent: animation,
//                 curve: Curves.easeOutCubic,
//               )),
//               child: child,
//             ),
//           );
//         },
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: ResponsiveFrame(
//         child: FadeTransition(
//           opacity: _fadeAnim,
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               const SizedBox(height: 16),

//               // Title Section: Outlined "NEON" + Glowing "TIC-TAC-TOE"
//               Column(
//                 children: [
//                   Stack(
//                     children: [
//                       Text(
//                         'NEON',
//                         style: AppTheme.neonTextStyle(
//                           fontSize: 44,
//                           glowColor: NeonColors.neonCyan,
//                           letterSpacing: 6,
//                         ).copyWith(
//                           foreground: Paint()
//                             ..style = PaintingStyle.stroke
//                             ..strokeWidth = 2.2
//                             ..color = NeonColors.neonCyan,
//                         ),
//                       ),
//                       Text(
//                         'NEON',
//                         style: AppTheme.neonTextStyle(
//                           fontSize: 44,
//                           glowColor: NeonColors.neonCyan,
//                           textColor: NeonColors.neonCyan.withValues(alpha: 0.15),
//                           letterSpacing: 6,
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 6),
//                   Text(
//                     'TIC-TAC-TOE',
//                     style: AppTheme.neonTextStyle(
//                       fontSize: 22,
//                       glowColor: NeonColors.neonPink,
//                       textColor: const Color(0xFFFFB8D5),
//                       letterSpacing: 3.5,
//                     ),
//                   ),
//                 ],
//               ),

//               // Center Animated XO Orbital Emblem
//               ScaleTransition(
//                 scale: _scaleAnim,
//                 child: SizedBox(
//                   width: 260,
//                   height: 260,
//                   child: Stack(
//                     alignment: Alignment.center,
//                     children: [
//                       AnimatedBuilder(
//                         animation: _orbitController,
//                         builder: (_, _) {
//                           return CustomPaint(
//                             size: const Size(260, 260),
//                             painter: SplashOrbitPainter(
//                               rotation: _orbitController.value * 6.28318,
//                             ),
//                           );
//                         },
//                       ),
//                       Row(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           CustomPaint(
//                             size: const Size(82, 82),
//                             painter: NeonXPainter(strokeWidth: 7.5),
//                           ),
//                           const SizedBox(width: 8),
//                           CustomPaint(
//                             size: const Size(82, 82),
//                             painter: NeonOPainter(strokeWidth: 7.5),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//               ),

//               // Bottom CTA Button & Tagline
//               Column(
//                 children: [
//                   _NeonActionButton(
//                     label: 'START GAME',
//                     glowColor: NeonColors.neonCyan,
//                     onTap: _navigateToHome,
//                   ),
//                   const SizedBox(height: 24),
//                   Text(
//                     'CYBER ARCADE EDITION',
//                     style: TextStyle(
//                       color: NeonColors.textMuted.withValues(alpha: 0.5),
//                       fontSize: 11,
//                       letterSpacing: 3,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                   const SizedBox(height: 8),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// class _NeonActionButton extends StatefulWidget {
//   final String label;
//   final Color glowColor;
//   final VoidCallback onTap;

//   const _NeonActionButton({
//     required this.label,
//     required this.glowColor,
//     required this.onTap,
//   });

//   @override
//   State<_NeonActionButton> createState() => _NeonActionButtonState();
// }

// class _NeonActionButtonState extends State<_NeonActionButton> {
//   bool _pressed = false;

//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTapDown: (_) => setState(() => _pressed = true),
//       onTapUp: (_) {
//         setState(() => _pressed = false);
//         widget.onTap();
//       },
//       onTapCancel: () => setState(() => _pressed = false),
//       child: AnimatedScale(
//         scale: _pressed ? 0.94 : 1.0,
//         duration: const Duration(milliseconds: 120),
//         child: Container(
//           padding: const EdgeInsets.symmetric(horizontal: 42, vertical: 16),
//           decoration: BoxDecoration(
//             color: widget.glowColor.withValues(alpha: 0.14),
//             borderRadius: BorderRadius.circular(14),
//             border: Border.all(color: widget.glowColor, width: 2),
//             boxShadow: AppTheme.neonGlow(widget.glowColor, intensity: 0.9),
//           ),
//           child: Text(
//             widget.label,
//             style: AppTheme.neonTextStyle(
//               fontSize: 17,
//               glowColor: widget.glowColor,
//               letterSpacing: 2.5,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/neon_painters.dart';
import '../home/mode_selection_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _orbitController;
  late final AnimationController _pulseController;
  late final AnimationController _entranceController;
  late final Animation<double> _scaleAnim;
  late final Animation<double> _fadeAnim;
  late final Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..forward();

    _scaleAnim = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOutBack,
    );
    _fadeAnim = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeIn,
    );
    _pulseAnim = Tween<double>(begin: 0.95, end: 1.04).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _orbitController.dispose();
    _pulseController.dispose();
    _entranceController.dispose();
    super.dispose();
  }

  void _navigateToHome() {
    HapticFeedback.mediumImpact();
    Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 450),
        pageBuilder: (_, _, _) => const ModeSelectionScreen(),
        transitionsBuilder: (_, animation, _, child) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.08, 0),
                end: Offset.zero,
              ).animate(CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              )),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ResponsiveFrame(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SizedBox(height: 16),

              // Title Section: Outlined "NEON" + Glowing "TIC-TAC-TOE"
              Column(
                children: [
                  Stack(
                    children: [
                      Text(
                        'NEON',
                        style: AppTheme.neonTextStyle(
                          fontSize: 44,
                          glowColor: NeonColors.neonCyan,
                          letterSpacing: 6,
                        ).copyWith(
                          foreground: Paint()
                            ..style = PaintingStyle.stroke
                            ..strokeWidth = 2.2
                            ..color = NeonColors.neonCyan,
                        ),
                      ),
                      Text(
                        'NEON',
                        style: AppTheme.neonTextStyle(
                          fontSize: 44,
                          glowColor: NeonColors.neonCyan,
                          textColor: NeonColors.neonCyan.withValues(alpha: 0.15),
                          letterSpacing: 6,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'TIC-TAC-TOE',
                    style: AppTheme.neonTextStyle(
                      fontSize: 22,
                      glowColor: NeonColors.neonPink,
                      textColor: const Color(0xFFFFB8D5),
                      letterSpacing: 3.5,
                    ),
                  ),
                ],
              ),

              // Center Animated Neon Brand Logo
              ScaleTransition(
                scale: _scaleAnim,
                child: ScaleTransition(
                  scale: _pulseAnim,
                  child: SizedBox(
                    width: 260,
                    height: 260,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Outer Rotating Cyber Ring
                        AnimatedBuilder(
                          animation: _orbitController,
                          builder: (_, _) {
                            return CustomPaint(
                              size: const Size(260, 260),
                              painter: SplashOrbitPainter(
                                rotation: _orbitController.value * 6.28318,
                              ),
                            );
                          },
                        ),

                        // Inner Glowing Circular Logo Badge
                        Container(
                          width: 178,
                          height: 178,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: NeonColors.surface.withValues(alpha: 0.85),
                            gradient: RadialGradient(
                              colors: [
                                NeonColors.neonPink.withValues(alpha: 0.20),
                                NeonColors.neonCyan.withValues(alpha: 0.12),
                                NeonColors.background.withValues(alpha: 0.90),
                              ],
                            ),
                            border: Border.all(
                              color: NeonColors.neonCyan.withValues(alpha: 0.65),
                              width: 2.0,
                            ),
                            boxShadow: [
                              ...AppTheme.neonGlow(NeonColors.neonCyan, intensity: 0.65),
                              ...AppTheme.neonGlow(NeonColors.neonPink, intensity: 0.45),
                            ],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Top Mini Crown / Bolt Icon
                              Icon(
                                Icons.bolt_rounded,
                                color: NeonColors.neonCyan,
                                size: 22,
                                shadows: [
                                  Shadow(
                                    color: NeonColors.neonCyan,
                                    blurRadius: 12,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),

                              // Neon X & O Emblem
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  CustomPaint(
                                    size: const Size(58, 58),
                                    painter: NeonXPainter(strokeWidth: 6.8),
                                  ),
                                  const SizedBox(width: 8),
                                  CustomPaint(
                                    size: const Size(58, 58),
                                    painter: NeonOPainter(strokeWidth: 6.8),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),

                              // Brand Subtitle inside Logo
                              Text(
                                'XO ARENA',
                                style: AppTheme.neonTextStyle(
                                  fontSize: 11,
                                  glowColor: NeonColors.neonPink,
                                  textColor: Colors.white,
                                  letterSpacing: 3.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Bottom CTA Button & Tagline
              Column(
                children: [
                  _NeonActionButton(
                    label: 'START GAME',
                    glowColor: NeonColors.neonCyan,
                    onTap: _navigateToHome,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'CYBER ARCADE EDITION',
                    style: TextStyle(
                      color: NeonColors.textMuted.withValues(alpha: 0.5),
                      fontSize: 11,
                      letterSpacing: 3,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NeonActionButton extends StatefulWidget {
  final String label;
  final Color glowColor;
  final VoidCallback onTap;

  const _NeonActionButton({
    required this.label,
    required this.glowColor,
    required this.onTap,
  });

  @override
  State<_NeonActionButton> createState() => _NeonActionButtonState();
}

class _NeonActionButtonState extends State<_NeonActionButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.94 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 42, vertical: 16),
          decoration: BoxDecoration(
            color: widget.glowColor.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: widget.glowColor, width: 2),
            boxShadow: AppTheme.neonGlow(widget.glowColor, intensity: 0.9),
          ),
          child: Text(
            widget.label,
            style: AppTheme.neonTextStyle(
              fontSize: 17,
              glowColor: widget.glowColor,
              letterSpacing: 2.5,
            ),
          ),
        ),
      ),
    );
  }
}