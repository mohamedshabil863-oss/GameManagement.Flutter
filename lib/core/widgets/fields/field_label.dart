import 'package:management_app/import_bindings.dart';

/// Small uppercase label above a custom input (same style as WordField label).
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: AppStyles.spacing6.h),
      child: Text(text.toUpperCase(), style: AppStyles.text11Px.w700.secondary.caps),
    );
  }
}

/// Small helper line under a field.
class FieldHelper extends StatelessWidget {
  const FieldHelper(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: AppStyles.spacing4.w, top: AppStyles.spacing6.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 6.r,
            height: 6.r,
            margin: EdgeInsets.only(top: 5.h, right: AppStyles.spacing6.w),
            decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.textSecondary),
          ),
          Expanded(child: Text(text, style: AppStyles.text12Px.w500.secondary)),
        ],
      ),
    );
  }
}
