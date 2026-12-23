import 'package:management_app/import_bindings.dart';

class SessionExpiredDialog extends StatelessWidget {
  const SessionExpiredDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: AlertDialog(
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppStyles.radiusCard),
          side:  BorderSide(color: AppColors.border),
        ),
        title: Text(
          'Token Expired',
          style: AppStyles.text22Px.w700.dark,
        ),
        content: Text(
          'Your Token has Expired',
          style: AppStyles.text16Px.w400.secondary,
        ),
        actionsPadding: const EdgeInsets.fromLTRB(
          AppStyles.spacing24,
          0,
          AppStyles.spacing24,
          AppStyles.spacing24,
        ),
        actions: [
          Button.outlined(
            title: 'Ok',
            onTap: () {
              Navigator.of(context).pop(true);
            },
            style: AppStyles.text13Px.w700.dark,
          ),
        ],
      ),
    );
  }
}
