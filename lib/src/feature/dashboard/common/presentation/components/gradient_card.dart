import 'package:management_app/import_bindings.dart';

/// Tappable game-gradient card with a soft glow circle.
/// Base of Game cards, Session card and Choose Game card.
class GradientCard extends StatelessWidget {
  const GradientCard({
    super.key,
    required this.game,
    required this.child,
    this.onTap,
    this.decoration,
  });

  final Game game;
  final Widget child;
  final VoidCallback? onTap;

  /// Background decoration (glow circle / watermark). Defaults to a glow circle.
  final Widget? decoration;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppStyles.radiusCard.r);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: AppStyles.gradientShadow(game.light),
      ),
      child: Material(
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [game.dark, game.light],
            ),
          ),
          child: InkWell(
            onTap: onTap,
            child: Stack(
              children: [
                decoration ??
                    Positioned(
                      right: -20.w,
                      top: -12.h,
                      child: Container(
                        width: 104.r,
                        height: 104.r,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.08),
                        ),
                      ),
                    ),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// White translucent circle with an arrow (right side of gradient cards).
class ArrowCircle extends StatelessWidget {
  const ArrowCircle({super.key, this.size = 40});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size.r,
      height: size.r,
      decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.20)),
      child: Icon(Icons.arrow_forward_rounded, size: (size / 2).r, color: Colors.white),
    );
  }
}
