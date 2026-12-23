import 'package:management_app/import_bindings.dart';

/// App logo and greeting at the top of the Login screen.
class LoginHeader extends StatelessWidget {
  const LoginHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 76.r,
          height: 76.r,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(AppStyles.radiusCard.r + 6),
            boxShadow: AppStyles.gradientShadow(AppColors.primary),
          ),
          child: Icon(Icons.confirmation_number_rounded, size: 38.r, color: AppColors.white),
        ),
        AppStyles.spacing20.verticalSpace,
        Text('Welcome Back', style: AppStyles.text26Px.w800.dark),
        AppStyles.spacing4.verticalSpace,
        Text('Sign in to continue', style: AppStyles.text14Px.w500.secondary),
      ],
    );
  }
}