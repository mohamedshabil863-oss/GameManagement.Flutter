import 'package:management_app/import_bindings.dart';

/// Strict 2-column grid with 12 gaps. An odd last tile stays half width.
class FeatureGrid extends StatelessWidget {
  const FeatureGrid({super.key, required this.features, required this.onTap});

  final List<AppFeature> features;
  final ValueChanged<AppFeature> onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < features.length; i += 2)
          Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: Row(
              children: [
                Expanded(child: FeatureTile(feature: features[i], onTap: () => onTap(features[i]))),
                AppStyles.spacing12.horizontalSpace,
                Expanded(
                  child: i + 1 < features.length
                      ? FeatureTile(feature: features[i + 1], onTap: () => onTap(features[i + 1]))
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
