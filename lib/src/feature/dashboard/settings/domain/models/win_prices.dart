import 'package:management_app/import_bindings.dart';

/// Win amount per tier + category for one game.
class WinPrices {
  const WinPrices([this.amounts = const {}]);

  final Map<PrizeTier, Map<DcCategory, int>> amounts;

  int amount(PrizeTier tier, DcCategory category) => amounts[tier]?[category] ?? 0;

  Map<String, dynamic> toJson() => {
        for (final t in PrizeTier.values) t.apiKey: {for (final c in t.categories) c.apiKey: amount(t, c)},
      };
}
