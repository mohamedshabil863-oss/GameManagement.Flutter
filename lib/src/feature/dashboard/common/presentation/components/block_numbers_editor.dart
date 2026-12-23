import 'package:management_app/import_bindings.dart';

/// Blocked numbers with their SUPER and BOX limits. Shared by User Limits
/// and Settings; refills when [initial] changes.
class BlockNumbersEditor extends StatefulWidget {
  const BlockNumbersEditor({
    super.key,
    required this.initial,
    required this.onSave,
    required this.isSaving,
    this.title = 'Block Booking Numbers',
  });

  final List<BlockedNumber> initial;
  final Future<String?> Function(List<BlockedNumber> value) onSave;
  final bool isSaving;
  final String title;

  @override
  State<BlockNumbersEditor> createState() => _BlockNumbersEditorState();
}

class _Row {
  _Row(this.number, int superLimit, int boxLimit)
      : superCtrl = TextEditingController(text: '$superLimit'),
        boxCtrl = TextEditingController(text: '$boxLimit');

  final String number;
  final TextEditingController superCtrl;
  final TextEditingController boxCtrl;

  void dispose() {
    superCtrl.dispose();
    boxCtrl.dispose();
  }
}

class _BlockNumbersEditorState extends State<BlockNumbersEditor> {
  static const _cols = [
    TableCol('NUMBER', flex: 8),
    TableCol('SUPER', flex: 9, align: TextAlign.center),
    TableCol('BOX', flex: 9, align: TextAlign.center),
  ];
  static const _trailing = 36.0;

  final List<_Row> _rows = [];
  final _newNumber = TextEditingController();
  String? _newError;

  @override
  void initState() {
    super.initState();
    _fill();
  }

  @override
  void didUpdateWidget(BlockNumbersEditor old) {
    super.didUpdateWidget(old);
    if (!identical(old.initial, widget.initial)) setState(_fill);
  }

  @override
  void dispose() {
    for (final r in _rows) {
      r.dispose();
    }
    _newNumber.dispose();
    super.dispose();
  }

  void _fill() {
    for (final r in _rows) {
      r.dispose();
    }
    _rows
      ..clear()
      ..addAll(widget.initial.map((b) => _Row(b.number, b.superLimit, b.boxLimit)));
  }

  void _add() {
    final n = _newNumber.text.trim();
    String? error;
    if (n.length != 3) {
      error = 'Enter a 3 digit number';
    } else if (_rows.any((r) => r.number == n)) {
      error = '$n is already added';
    }
    setState(() {
      _newError = error;
      if (error == null) {
        _rows.insert(0, _Row(n, 0, 0));
        _newNumber.clear();
      }
    });
  }

  void _remove(_Row row) {
    setState(() => _rows.remove(row));
    row.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final list = [
      for (final r in _rows)
        BlockedNumber(
          number: r.number,
          superLimit: int.tryParse(r.superCtrl.text.trim()) ?? 0,
          boxLimit: int.tryParse(r.boxCtrl.text.trim()) ?? 0,
        ),
    ];
    final error = await widget.onSave(list);
    if (mounted) AppSnack.show(context, error ?? 'Blocked numbers saved');
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppCard(
          title: widget.title,
          trailing: Text('${_rows.length} Numbers Configured', style: AppStyles.text12Px.w600.secondary),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: WordField.number(
                      controller: _newNumber,
                      hintText: 'Add number (e.g. 123)',
                      maxLength: 3,
                      errorText: _newError,
                      onChanged: (_) {
                        if (_newError != null) setState(() => _newError = null);
                      },
                      onFieldSubmitted: (_) => _add(),
                    ),
                  ),
                  AppStyles.spacing8.horizontalSpace,
                  Button.tonal(title: 'Add', icon: Icons.add_rounded, width: 88.w, onTap: _add),
                ],
              ),
              AppStyles.spacing16.verticalSpace,
              AppTable(
                columns: _cols,
                trailingWidth: _trailing,
                emptyText: 'No numbers added',
                children: [
                  for (final r in _rows)
                    AppTableRow(
                      key: ObjectKey(r),
                      columns: _cols,
                      trailingWidth: _trailing,
                      height: 60,
                      cells: [
                        Text(r.number, style: AppStyles.text16Px.w800.dark.copyWith(letterSpacing: 1.5)),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: AppStyles.spacing4.w),
                          child: TableNumberField(controller: r.superCtrl),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: AppStyles.spacing4.w),
                          child: TableNumberField(controller: r.boxCtrl),
                        ),
                      ],
                      trailing: IconButton(
                        onPressed: () => _remove(r),
                        padding: EdgeInsets.zero,
                        icon: Icon(Icons.delete_outline_rounded, size: AppStyles.iconSize.r, color: AppColors.danger),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        AppStyles.spacing16.verticalSpace,
        Button.filled(title: 'Save Numbers', icon: Icons.check_rounded, isLoading: widget.isSaving, onTap: _save),
      ],
    );
  }
}
