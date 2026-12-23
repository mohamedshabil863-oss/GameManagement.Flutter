import 'package:management_app/import_bindings.dart';

/// Role tile + role name, then "Select Game" heading.
class ChooseGameHeader extends StatelessWidget {
  const ChooseGameHeader({super.key, required this.role});

  final UserRole role;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const IconTile(icon: Icons.terminal_rounded, size: 36),
            AppStyles.spacing10.horizontalSpace,
            Text(
              role.label,
              style: AppStyles.text20Px.w700.dark,
            ),
          ],
        ),
        AppStyles.spacing16.verticalSpace,
        Text(
          'Select Game',
          style: AppStyles.text18Px.w700.dark,
        ),
        AppStyles.spacing2.verticalSpace,
        Text(
          'Choose vertical to initiate monitoring & draw limits',
          style: AppStyles.text12Px.w500.secondary,
        ),
      ],
    );
  }
}
