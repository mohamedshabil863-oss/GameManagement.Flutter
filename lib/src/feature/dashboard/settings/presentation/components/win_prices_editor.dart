import 'package:management_app/import_bindings.dart';

/// Win amount per category, grouped by prize tier.
class WinPricesEditor extends StatefulWidget {
  const WinPricesEditor({super.key, required this.initial, required this.onSave, required this.isSaving});

  final WinPrices initial;
  final Future<String?> Function(WinPrices value) onSave;
  final bool isSaving;

  @override
  State<WinPricesEditor> createState() => _WinPricesEditorState();
}

class _WinPricesEditorState extends State<WinPricesEditor> {
  static const _cols = [TableCol('CATEGORY'), TableCol('TYPE'), TableCol('AMOUNT', align: TextAlign.center)];

  final Map<(PrizeTier, DcCategory), TextEditingController> _ctrls = {
    for (final t in PrizeTier.values)
      for (final c in t.categories) (t, c): TextEditingController(),
  };

  @override
  void initState() {
    super.initState();
    _fill();
  }

  @override
  void didUpdateWidget(WinPricesEditor old) {
    super.didUpdateWidget(old);
    if (!identical(old.initial, widget.initial)) _fill();
  }

  @override
  void dispose() {
    for (final c in _ctrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _fill() {
    for (final MapEntry(key: (tier, cat), value: ctrl) in _ctrls.entries) {
      ctrl.text = '${widget.initial.amount(tier, cat)}';
    }
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final amounts = <PrizeTier, Map<DcCategory, int>>{};
    for (final MapEntry(key: (tier, cat), value: ctrl) in _ctrls.entries) {
      (amounts[tier] ??= {})[cat] = int.tryParse(ctrl.text.trim()) ?? 0;
    }
    final error = await widget.onSave(WinPrices(amounts));
    if (mounted) AppSnack.show(context, error ?? 'Win prices saved');
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppTable(
          columns: _cols,
          children: [
            for (final tier in PrizeTier.values) ...[
              AppTableGroup(tier.label),
              for (final c in tier.categories)
                AppTableRow(
                  columns: _cols,
                  cells: [
                    Text(c.label, style: AppTable.cellStyle(bold: true)),
                    Text(c.group, style: AppTable.cellStyle(color: AppColors.textSecondary)),
                    TableNumberField(controller: _ctrls[(tier, c)]!),
                  ],
                ),
            ],
          ],
        ),
        AppStyles.spacing16.verticalSpace,
        Button.filled(title: 'Save Prices', icon: Icons.check_rounded, isLoading: widget.isSaving, onTap: _save),
        CancelButton(enabled: !widget.isSaving),
      ],
    );
  }
}
