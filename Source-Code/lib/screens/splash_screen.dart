import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../data/stories_data.dart';
import '../models/app_language.dart';
import '../theme/app_theme.dart';
import '../widgets/kadhora_ornament.dart';
import '../widgets/village_festival_scene.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.onFinished});

  final VoidCallback onFinished;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _ambientController;
  late final AnimationController _introController;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _titleOpacity;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _metaOpacity;
  late final Animation<double> _progress;
  bool _didFinish = false;

  @override
  void initState() {
    super.initState();

    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5200),
    )..repeat();

    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    );

    _logoOpacity = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.0, 0.30, curve: Curves.easeOut),
    );
    _logoScale = Tween<double>(begin: 0.84, end: 1.0).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.0, 0.38, curve: Curves.easeOutBack),
      ),
    );
    _titleOpacity = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.18, 0.48, curve: Curves.easeOut),
    );
    _titleSlide = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.18, 0.48, curve: Curves.easeOutCubic),
      ),
    );
    _metaOpacity = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.36, 0.65, curve: Curves.easeOut),
    );
    _progress = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.24, 1.0, curve: Curves.easeOutQuart),
    );

    _introController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _complete();
      }
    });
    _introController.forward();
  }

  void _complete() {
    if (_didFinish || !mounted) return;
    _didFinish = true;
    widget.onFinished();
  }

  @override
  void dispose() {
    _ambientController.dispose();
    _introController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final storyCount = StoriesData.all.length;
    final langCount = AppLanguage.supported.length;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _complete,
      child: Scaffold(
        backgroundColor: const Color(0xFF0B0A14),
        body: Stack(
          fit: StackFit.expand,
          children: [
            // Full-screen illustrated Indian village festival at night
            VillageFestivalScene(animation: _ambientController),

            // Cinematic dark vignette overlay for crisp golden/white typography
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, -0.05),
                  radius: 1.05,
                  colors: [
                    Color(0x88140D0B),
                    Color(0xBB100A0A),
                    Color(0xDD090608),
                  ],
                  stops: [0.0, 0.55, 1.0],
                ),
              ),
            ),

            // Centered heritage brand lockup
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 28),
                child: Column(
                  children: [
                    const Spacer(flex: 3),

                    // Glowing golden "K" crest
                    FadeTransition(
                      opacity: _logoOpacity,
                      child: ScaleTransition(
                        scale: _logoScale,
                        child: AnimatedBuilder(
                          animation: _ambientController,
                          builder: (context, child) {
                            final glowSpread =
                                18.0 + 6.0 * (0.5 + 0.5 * (1 - (_ambientController.value - 0.5).abs() * 2));
                            return Container(
                              width: 96,
                              height: 96,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFF1F120E),
                                border: Border.all(
                                  color: KadhoraColors.marigoldGold,
                                  width: 2.0,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: KadhoraColors.marigoldGold
                                        .withValues(alpha: 0.42),
                                    blurRadius: glowSpread * 1.6,
                                    spreadRadius: 2,
                                  ),
                                  BoxShadow(
                                    color: KadhoraColors.templeCrimson
                                        .withValues(alpha: 0.45),
                                    blurRadius: glowSpread * 2.2,
                                    spreadRadius: 4,
                                  ),
                                ],
                              ),
                              child: Container(
                                margin: const EdgeInsets.all(5),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: KadhoraColors.marigoldGold
                                        .withValues(alpha: 0.45),
                                    width: 1.0,
                                  ),
                                ),
                                child: child,
                              ),
                            );
                          },
                          child: const Center(
                            child: Text(
                              'K',
                              style: TextStyle(
                                fontFamily: 'Georgia',
                                fontSize: 48,
                                fontWeight: FontWeight.w700,
                                color: KadhoraColors.marigoldGold,
                                height: 1.0,
                                shadows: [
                                  Shadow(
                                    color: Color(0xAAE8B437),
                                    blurRadius: 16,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 26),

                    // White KADHORA title
                    FadeTransition(
                      opacity: _titleOpacity,
                      child: SlideTransition(
                        position: _titleSlide,
                        child: const Text(
                          AppConstants.appName,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Georgia',
                            fontSize: 38,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 7.0,
                            color: Colors.white,
                            shadows: [
                              Shadow(
                                color: Color(0x80000000),
                                blurRadius: 18,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Decorative golden diamond divider
                    FadeTransition(
                      opacity: _titleOpacity,
                      child: KadhoraOrnamentDivider(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 28,
                          vertical: 16,
                        ),
                        color: KadhoraColors.marigoldGold.withValues(alpha: 0.48),
                        accentColor: KadhoraColors.marigoldGold,
                      ),
                    ),

                    // Tagline & story/language count
                    FadeTransition(
                      opacity: _metaOpacity,
                      child: Column(
                        children: [
                          Text(
                            AppConstants.appTagline.toUpperCase(),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 2.0,
                              color: KadhoraColors.ivoryCanvas
                                  .withValues(alpha: 0.9),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0x66221612),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: KadhoraColors.marigoldGold
                                    .withValues(alpha: 0.5),
                              ),
                            ),
                            child: Text(
                              '$storyCount Folk Stories  ·  $langCount Languages',
                              style: const TextStyle(
                                color: KadhoraColors.parchment,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const Spacer(flex: 3),

                    // Golden loading indicator
                    FadeTransition(
                      opacity: _metaOpacity,
                      child: AnimatedBuilder(
                        animation: _progress,
                        builder: (context, _) {
                          return Column(
                            children: [
                              SizedBox(
                                width: 172,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: LinearProgressIndicator(
                                    value: _progress.value,
                                    minHeight: 3.2,
                                    backgroundColor: Colors.white
                                        .withValues(alpha: 0.16),
                                    valueColor: const AlwaysStoppedAnimation(
                                      KadhoraColors.marigoldGold,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Illuminating stories...',
                                style: TextStyle(
                                  color: KadhoraColors.parchment
                                      .withValues(alpha: 0.72),
                                  fontSize: 11.5,
                                  fontStyle: FontStyle.italic,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
