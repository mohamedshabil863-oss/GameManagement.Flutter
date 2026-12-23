import 'package:management_app/import_bindings.dart';

/// Small uppercase label above a card ("ACCOUNT CREDENTIALS").
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(AppStyles.spacing4.w, 0, AppStyles.spacing4.w, AppStyles.spacing8.h),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text.toUpperCase(),
              style: AppStyles.text11Px.w700.secondary.copyWith(letterSpacing: 0.8),
            ),
          ),
          if (trailing case final trailing?) trailing,
        ],
      ),
    );
  }
}
