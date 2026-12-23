import 'package:management_app/import_bindings.dart';

/// Booking totals and the submit button.
class BookingBottomBar extends StatelessWidget {
  const BookingBottomBar({
    super.key,
    required this.game,
    required this.count,
    required this.dAmount,
    required this.cAmount,
    required this.isSubmitting,
    required this.onSubmit,
  });

  final Game game;
  final int count;
  final double dAmount;
  final double cAmount;
  final bool isSubmitting;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    Widget total(String label, String value, CrossAxisAlignment align) => Column(
          crossAxisAlignment: align,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: AppTable.headStyle()),
            Text(value, style: AppStyles.text14Px.size(15).w800.dark),
          ],
        );

    return SafeArea(
      top: false,
      child: Container(
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 12.h),
        decoration: BoxDecoration(
          color: AppColors.white,
          border: Border(top: BorderSide(color: AppColors.border)),
          boxShadow: [BoxShadow(color: AppColors.shadowPrimary, blurRadius: 12, offset: Offset(0, -4))],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                total('COUNT', '$count', CrossAxisAlignment.start),
                total('D.AMOUNT', dAmount.rupee, CrossAxisAlignment.center),
                total('C.AMOUNT', cAmount.rupee, CrossAxisAlignment.end),
              ],
            ),
            AppStyles.spacing10.verticalSpace,
            Button.filled(
              title: 'SUBMIT',
              color: game.dark,
              isLoading: isSubmitting,
              onTap: onSubmit,
            ),
          ],
        ),
      ),
    );
  }
}