import 'package:management_app/import_bindings.dart';

/// TOTAL BILLS | TOTAL D.AMT | TOTAL C.AMT card.
class ReportMetrics extends StatelessWidget {
  const ReportMetrics({super.key, required this.result, required this.color});

  final ReportResult result;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final metrics = result.metrics;
    return AppCard(
      title: result.metricsTitle,
      child: IntrinsicHeight(
        child: Row(
          children: [
            for (var i = 0; i < metrics.length; i++) ...[
              if (i > 0)
                VerticalDivider(width: AppStyles.spacing24.w, color: AppColors.borderNeutral),
              Expanded(child: _Metric(metric: metrics[i], color: color)),
            ],
          ],
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.metric, required this.color});

  final ReportMetric metric;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(metric.label.toUpperCase(), style: AppStyles.text11Px.w700.secondary.caps),
        AppStyles.spacing6.verticalSpace,
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(metric.value, style: AppStyles.text22Px.w800.kcolor(color)),
        ),
        if (metric.sub != null) ...[
          AppStyles.spacing2.verticalSpace,
          Text(metric.sub!, style: AppStyles.text11Px.w500.secondary),
        ],
      ],
    );
  }
}