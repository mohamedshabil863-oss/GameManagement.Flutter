import 'package:management_app/import_bindings.dart';

/// Draw date of the live monitor and when it was last refreshed.
class MonitorDateCard extends StatelessWidget {
  const MonitorDateCard({super.key, required this.date, this.updatedAt});

  final DateTime date;
  final DateTime? updatedAt;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          const IconTile(icon: Icons.event_available_rounded, size: 48),
          AppStyles.spacing12.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('DRAW DATE', style: AppStyles.text11Px.w700.secondary.caps),
                AppStyles.spacing2.verticalSpace,
                Text(date.ddMMMYYYY, style: AppStyles.text16Px.w800.dark),
              ],
            ),
          ),
          if (updatedAt != null)
            StatusPill(label: 'Live ${updatedAt!.hhmma}', color: AppColors.success),
        ],
      ),
    );
  }
}