import 'package:management_app/import_bindings.dart';

enum TicketPriceLayout {
  /// 3 labelled fields in a card (Set Ticket Price for a user).
  fields,

  /// Rate sheet table (Master Settings → Ticket Price).
  table,
}

/// Single, double and triple number prices. Shared by User Limits and
/// Settings; refills when [initial] changes.
class TicketPriceEditor extends StatefulWidget {
  const TicketPriceEditor({
    super.key,
    required this.initial,
    required this.onSave,
    required this.isSaving,
    this.layout = TicketPriceLayout.fields,
    this.saveLabel = 'Save',
  });

  final TicketPrice initial;

  /// Returns an error message or null.
  final Future<String?> Function(TicketPrice value) onSave;
  final bool isSaving;
  final TicketPriceLayout layout;
  final String saveLabel;

  @override
  State<TicketPriceEditor> createState() => _TicketPriceEditorState();
}

class _TicketPriceEditorState extends State<TicketPriceEditor> {
  final _single = TextEditingController();
  final _double = TextEditingController();
  final _triple = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fill();
  }

  @override
  void didUpdateWidget(TicketPriceEditor old) {
    super.didUpdateWidget(old);
    if (!identical(old.initial, widget.initial)) _fill();
  }

  @override
  void dispose() {
    _single.dispose();
    _double.dispose();
    _triple.dispose();
    super.dispose();
  }

  void _fill() {
    _single.text = widget.initial.single.fieldText;
    _double.text = widget.initial.double.fieldText;
    _triple.text = widget.initial.triple.fieldText;
  }

  num _v(TextEditingController c) => (num.tryParse(c.text.trim()) ?? 0).paise;

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final error = await widget.onSave(
      TicketPrice(
        single: _v(_single),
        double: _v(_double),
        triple: _v(_triple),
      ),
    );
    if (mounted) AppSnack.show(context, error ?? 'Ticket price saved');
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        widget.layout == TicketPriceLayout.fields ? _fields() : _table(),
        AppStyles.spacing16.verticalSpace,
        Button.filled(
          title: widget.saveLabel,
          icon: Icons.check_rounded,
          isLoading: widget.isSaving,
          onTap: _save,
        ),
      ],
    );
  }

  Widget _fields() => AppCard(
    title: 'Ticket Price',
    child: Column(
      children: [
        WordField.decimal(
          controller: _single,
          label: 'Single No. Price',
          hintText: '0',
        ),
        AppStyles.spacing12.verticalSpace,
        WordField.decimal(
          controller: _double,
          label: 'Double No. Price',
          hintText: '0',
        ),
        AppStyles.spacing12.verticalSpace,
        WordField.decimal(
          controller: _triple,
          label: 'Triple No. Price',
          hintText: '0',
        ),
      ],
    ),
  );

  Widget _table() {
    const cols = [
      TableCol('TIER', flex: 2),
      TableCol('PRICE', align: TextAlign.center),
    ];
    Widget row(String title, String sub, TextEditingController ctrl) =>
        AppTableRow(
          columns: cols,
          height: 76,
          cells: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTable.cellStyle(bold: true)),
                AppStyles.spacing2.verticalSpace,
                Text(sub, style: AppStyles.text12Px.w500.secondary),
              ],
            ),
            Padding(
              padding: EdgeInsets.only(right: AppStyles.spacing12.w),
              child: TableNumberField(controller: ctrl, decimal: true),
            ),
          ],
        );

    return AppTable(
      columns: cols,
      children: [
        row('Single No', 'Base digit wager', _single),
        row('2 Digit No', 'Pair match standard', _double),
        row('3 Digit No', 'Trio combination entry', _triple),
      ],
    );
  }
}
