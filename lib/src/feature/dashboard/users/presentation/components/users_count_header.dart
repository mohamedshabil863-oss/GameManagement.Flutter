import 'package:management_app/import_bindings.dart';

/// Total and blocked user counts above the user list.
class UsersCountHeader extends StatelessWidget {
  const UsersCountHeader({super.key, required this.total, required this.blocked, required this.childRole});

  final int total;
  final int blocked;
  final UserRole childRole;

  @override
  Widget build(BuildContext context) {
    final muted = AppStyles.text11Px.w700.secondary.copyWith(letterSpacing: 0.8);
    return Padding(
      padding: EdgeInsets.fromLTRB(4.w, 4.h, 4.w, 12.h),
      child: Row(
        children: [
          Text('TOTAL', style: muted),
          Text('  •  ', style: muted),
          Text(
            '$total ${childRole.label}${total == 1 ? '' : 's'}',
            style: AppStyles.text12Px.w600.kcolor(AppColors.textBody),
          ),
          if (blocked > 0) ...[
            AppStyles.spacing8.horizontalSpace,
            Text(
              '$blocked Blocked',
              style: AppStyles.text12Px.w600.danger,
            ),
          ],
        ],
      ),
    );
  }
}
