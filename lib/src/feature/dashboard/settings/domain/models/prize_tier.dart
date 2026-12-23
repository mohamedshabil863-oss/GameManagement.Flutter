import 'package:management_app/import_bindings.dart';

/// Result tiers. First Prize pays every category; the rest pay SUPER only.
enum PrizeTier {
  first('First Prize'),
  second('Second Prize'),
  third('Third Prize'),
  fourth('Fourth Prize'),
  fifth('Fifth Prize'),
  complimentary('Complimentary');

  const PrizeTier(this.label);
  final String label;

  String get apiKey => name;

  List<DcCategory> get categories => this == first ? DcCategory.values : const [DcCategory.superNo];
}
