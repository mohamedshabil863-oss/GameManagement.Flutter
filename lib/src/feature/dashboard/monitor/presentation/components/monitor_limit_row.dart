import 'package:management_app/import_bindings.dart';

/// Set Monitor row: [1]  [SUPER]  [ 50 ]  (error under the field).
class MonitorLimitRow extends StatelessWidget {
  const MonitorLimitRow({
    super.key,
    required this.position,
    required this.lsk,
    required this.controller,
    this.errorText,
    this.onChanged,
  });

  final int position;
  final Lsk lsk;
  final TextEditingController controller;
  final String? errorText;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: AppStyles.spacing12.w, vertical: AppStyles.spacing8.h),
      decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.borderNeutral))),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Padding(
              padding: EdgeInsets.only(top: AppStyles.spacing10.h),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  width: 24.r,
                  height: 24.r,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.primaryTint,
                    borderRadius: BorderRadius.circular(AppStyles.radiusPill.r),
                  ),
                  child: Text('$position', style: AppStyles.text12Px.w800.primary),
                ),
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: Padding(
              padding: EdgeInsets.only(top: AppStyles.spacing12.h),
              child: Align(
                alignment: Alignment.centerLeft,
                child: StatusPill(label: lsk.label, color: AppColors.primary, showDot: false),
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: WordField.number(
              controller: controller,
              hintText: '0',
              textAlign: TextAlign.center,
              textInputAction: TextInputAction.next,
              errorText: errorText,
              onChanged: onChanged,
              contentPadding: EdgeInsets.symmetric(horizontal: AppStyles.spacing8.w, vertical: AppStyles.spacing10.h),
            ),
          ),
        ],
      ),
    );
  }
}