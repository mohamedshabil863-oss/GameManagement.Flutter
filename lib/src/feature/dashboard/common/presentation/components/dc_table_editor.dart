import 'package:management_app/import_bindings.dart';

/// Editable DC table with "Set Zero DC", Save and Back.
/// Master Settings → Set DC, and Set DC for Admin / Dealer / Sub Dealer.
/// Refills when [initial] changes (new user / game loaded).
class DcTableEditor extends StatefulWidget {
  const DcTableEditor({super.key, required this.initial, required this.onSave, required this.isSaving});

  final GameDc initial;

  /// Returns an error message or null.
  final Future<String?> Function(GameDc value) onSave;
  final bool isSaving;

  @override
  State<DcTableEditor> createState() => _DcTableEditorState();
}

class _DcTableEditorState extends State<DcTableEditor> {
  final Map<DcRate, TextEditingController> _ctrls = {
    for (final r in DcRate.values) r: TextEditingController(),
  };

  @override
  void initState() {
    super.initState();
    _fill(widget.initial);
  }

  @override
  void didUpdateWidget(DcTableEditor old) {
    super.didUpdateWidget(old);
    if (!identical(old.initial, widget.initial)) _fill(widget.initial);
  }

  @override
  void dispose() {
    for (final c in _ctrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _fill(GameDc dc) {
    for (final r in DcRate.values) {
      _ctrls[r]!.text = '${dc.amount(r)}';
    }
  }

  /// Fills 0 in every row (saved only on SAVE).
  void _setZero() {
    FocusScope.of(context).unfocus();
    _fill(GameDc.zero);
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final error = await widget.onSave(GameDc({
      for (final r in DcRate.values) r: int.tryParse(_ctrls[r]!.text.trim()) ?? 0,
    }));
    if (mounted) AppSnack.show(context, error ?? 'DC saved');
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: widget.isSaving ? null : _setZero,
          borderRadius: BorderRadius.circular(6.r),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: AppStyles.spacing6.h, horizontal: 2.w),
            child: Text('Set Zero DC', style: AppStyles.text14Px.w600.primary),
          ),
        ),
        AppStyles.spacing6.verticalSpace,
        DcTable(controllers: _ctrls),
        AppStyles.spacing20.verticalSpace,
        Row(
          children: [
            Button.filled(
              title: 'SAVE',
              width: 110.w,
              isLoading: widget.isSaving,
              onTap: _save,
            ),
            AppStyles.spacing12.horizontalSpace,
            Button.tonal(
              title: 'Back',
              width: 110.w,
              color: AppColors.textMuted,
              isDisabled: widget.isSaving,
              onTap: () => Navigator.of(context).maybePop(),
            ),
          ],
        ),
      ],
    );
  }
}