import 'package:management_app/import_bindings.dart';

/// One card with a Switch row per permission.
class PermissionSwitches extends StatelessWidget {
  const PermissionSwitches({super.key, required this.options, required this.selected, required this.onChanged});

  final List<UserPermission> options;
  final Set<UserPermission> selected;
  final void Function(UserPermission permission, bool on) onChanged;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
      child: Column(
        children: [
          for (var i = 0; i < options.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: AppColors.borderNeutral),
            SizedBox(
              height: 52.h,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      options[i].label,
                      style: AppStyles.text14Px.w500.kcolor(AppColors.textBody),
                    ),
                  ),
                  Switch(value: selected.contains(options[i]), onChanged: (v) => onChanged(options[i], v)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
