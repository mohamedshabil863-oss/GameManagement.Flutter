import 'package:management_app/import_bindings.dart';

/// Top bar of Number Booking: game, copy and camera actions.
class BookingHeader extends StatelessWidget {
  const BookingHeader({super.key, required this.game, required this.onMenu, required this.onCopy, this.onCamera});

  final Game game;
  final VoidCallback onMenu;
  final VoidCallback onCopy;

  /// Null = disabled (not confirmed yet).
  final VoidCallback? onCamera;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56.h,
      padding: EdgeInsets.symmetric(horizontal: 8.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          IconButton(onPressed: onMenu, icon: Icon(Icons.menu_rounded, size: 22.r, color: AppColors.textPrimary)),
          Text(game.label, style: AppStyles.text20Px.w800.kcolor(game.dark)),
          const Spacer(),
          IconButton(
            tooltip: 'Copy',
            onPressed: onCopy,
            icon: Icon(Icons.content_copy_rounded, size: 18.r, color: AppColors.textBody),
          ),
          IconButton(
            tooltip: 'Scan',
            onPressed: onCamera,
            icon: Icon(Icons.photo_camera_outlined, size: 20.r, color: AppColors.textBody),
          ),
          Padding(
            padding: EdgeInsets.only(left: 4.w, right: 8.w),
            child: HeaderAvatar(color: game.dark),
          ),
        ],
      ),
    );
  }
}
