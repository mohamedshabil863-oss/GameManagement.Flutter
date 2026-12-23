import 'package:management_app/import_bindings.dart';

class SecurityBlockedView extends StatelessWidget {
  const SecurityBlockedView({super.key, required this.threat});

  final SecurityThreat threat;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(24.r),
            child: Column(
              children: [
                const Spacer(),
                Icon(Icons.gpp_bad_rounded, size: 64.r, color: AppColors.danger),
                AppStyles.spacing20.verticalSpace,
                Text('Security alert', textAlign: TextAlign.center, style: AppStyles.text22Px.w700.dark),
                AppStyles.spacing8.verticalSpace,
                Text(threat.message, textAlign: TextAlign.center, style: AppStyles.text14Px.w500.secondary),
                const Spacer(),
                Button.filled(title: 'Close app', color: AppColors.danger, onTap: SystemNavigator.pop),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
