import 'package:management_app/import_bindings.dart';

/// Scaffold for the inner dashboard screens.
/// Back button, title, optional actions and the current game.
class GameScreen extends StatelessWidget {
  const GameScreen({
    super.key,
    required this.title,
    required this.body,
    this.showGameChip = true,
    this.actions = const [],
    this.bottom,
    this.onBack,
  });

  final String title;
  final Widget body;
  final bool showGameChip;
  final List<Widget> actions;

  /// Fixed bottom area (e.g. Add button).
  final Widget? bottom;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _Header(
              title: title,
              showGameChip: showGameChip,
              actions: actions,
              onBack: onBack ?? () => Navigator.of(context).maybePop(),
            ),
            Expanded(child: body),
          ],
        ),
      ),
      bottomNavigationBar: bottom == null
          ? null
          : SafeArea(
              top: false,
              child: Container(
                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: bottom,
              ),
            ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.showGameChip,
    required this.actions,
    required this.onBack,
  });

  final String title;
  final bool showGameChip;
  final List<Widget> actions;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final game = context.select((GameCubit c) => c.state.selected);

    return Container(
      height: 64.h,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Material(
            color: AppColors.primaryTint,
            borderRadius: BorderRadius.circular(AppStyles.radiusButton.r),
            child: InkWell(
              onTap: onBack,
              borderRadius: BorderRadius.circular(AppStyles.radiusButton.r),
              child: SizedBox(
                width: 40.r,
                height: 40.r,
                child: Icon(Icons.arrow_back_rounded, size: 18.r, color: AppColors.textPrimary),
              ),
            ),
          ),
          AppStyles.spacing10.horizontalSpace,
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppStyles.text18Px.w700.dark,
            ),
          ),
          ...actions,
          if (showGameChip && game != null) ...[
            AppStyles.spacing8.horizontalSpace,
            GameChip(game: game),
          ],
          AppStyles.spacing8.horizontalSpace,
          const HeaderAvatar(),
        ],
      ),
    );
  }
}

/// Round avatar at the right of every header.
class HeaderAvatar extends StatelessWidget {
  const HeaderAvatar({super.key, this.color});

  /// Default: the selected game's colour.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32.r,
      height: 32.r,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color ?? AppColors.primary),
      child: Icon(Icons.person_outline_rounded, size: 16.r, color: Colors.white),
    );
  }
}