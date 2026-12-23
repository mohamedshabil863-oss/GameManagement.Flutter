import 'package:management_app/import_bindings.dart';

/// One active sale limit with a delete action.
class SaleLimitTile extends StatelessWidget {
  const SaleLimitTile({super.key, required this.item, required this.onDelete});

  final SaleLimit item;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.username,
                  style: AppStyles.text14Px.w700.dark,
                ),
                AppStyles.spacing4.verticalSpace,
                Row(
                  children: [
                    GameChip(game: item.game),
                    AppStyles.spacing8.horizontalSpace,
                    Text(
                      item.amount.grouped,
                      style: AppStyles.text13Px.w700.kcolor(AppColors.textBody),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Button.outlined(
            title: 'Delete',
            icon: Icons.delete_outline_rounded,
            color: AppColors.danger,
            width: 104.w,
            height: 34.h,
            style: AppStyles.text12Px.w700.danger,
            onTap: onDelete,
          ),
        ],
      ),
    );
  }
}
