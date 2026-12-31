import 'package:material_ui/material_ui.dart';

import '../models/story.dart';

class StoryArtworkBanner extends StatelessWidget {
  const StoryArtworkBanner({
    super.key,
    required this.story,
    this.height = 140,
    this.borderRadius = const BorderRadius.all(Radius.circular(18)),
    this.showRegionBadge = true,
  });

  final Story story;
  final double height;
  final BorderRadius borderRadius;
  final bool showRegionBadge;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              story.accentColor,
              story.secondaryColor,
            ],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -24,
              top: -24,
              child: Container(
                width: height * 0.9,
                height: height * 0.9,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.18),
                    width: 2,
                  ),
                ),
              ),
            ),
            Positioned(
              right: -4,
              top: -4,
              child: Container(
                width: height * 0.55,
                height: height * 0.55,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.12),
                ),
              ),
            ),
            Positioned(
              left: 16,
              bottom: 14,
              child: Icon(
                story.icon,
                color: Colors.white.withValues(alpha: 0.92),
                size: height >= 160 ? 44 : 32,
              ),
            ),
            if (showRegionBadge)
              Positioned(
                left: 12,
                top: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.28),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    story.state,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
