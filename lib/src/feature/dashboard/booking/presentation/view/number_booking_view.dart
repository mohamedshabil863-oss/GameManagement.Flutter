import 'package:management_app/import_bindings.dart';

/// Number Booking for Dealer (with Sub Dealer button) and Sub Dealer.
class NumberBookingView extends StatelessWidget {
  const NumberBookingView({super.key, required this.role});

  final UserRole role;

  @override
  Widget build(BuildContext context) {
    final game = context.read<GameCubit>().state.selected ?? Game.dr1;
    return BlocProvider(
      create: (_) => BookingCubit(game: game)..loadRates(),
      child: _BookingBody(isDealer: role == UserRole.dealer),
    );
  }
}

class _BookingBody extends StatefulWidget {
  const _BookingBody({required this.isDealer});
  final bool isDealer;

  @override
  State<_BookingBody> createState() => _BookingBodyState();
}

class _BookingBodyState extends State<_BookingBody> {
  final _customer = TextEditingController();
  final _start = TextEditingController();
  final _end = TextEditingController();
  final _count = TextEditingController();
  final _boxCount = TextEditingController();
  final _startFocus = FocusNode();

  BookingCubit get _cubit => context.read<BookingCubit>();

  @override
  void dispose() {
    _customer.dispose();
    _start.dispose();
    _end.dispose();
    _count.dispose();
    _boxCount.dispose();
    _startFocus.dispose();
    super.dispose();
  }

  void _add(List<Lsk> lsks) {
    final error = _cubit.add(
      lsks: lsks,
      start: _start.text,
      end: _end.text,
      count: int.tryParse(_count.text.trim()) ?? 0,
      boxCount: int.tryParse(_boxCount.text.trim()) ?? 0,
    );
    if (error != null) {
      AppSnack.show(context, error);
      return;
    }
    // Ready for the next number; keep COUNT values.
    _start.clear();
    _end.clear();
    _startFocus.requestFocus();
  }

  Future<void> _pickSubDealer() async {
    final picked = await SubDealerPicker.show(context, current: _cubit.state.subDealer);
    if (mounted) _cubit.setSubDealer(picked);
  }

  Future<void> _copy() async {
    final s = _cubit.state;
    if (s.entries.isEmpty) {
      AppSnack.show(context, 'Nothing to copy');
      return;
    }
    final text = [
      '${s.game.label} • ${_customer.text.trim()}',
      ...s.entries.map((e) => e.toShareLine()),
      'Total: ${s.totalCount} • ${s.totalD.rupee}',
    ].join('\n');
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) AppSnack.show(context, 'Copied');
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final game = _cubit.state.game;
    final result = await _cubit.submit(_customer.text);
    if (!mounted || result == null) return;

    switch (result) {
      case SubmitSaved(:final receipt):
        _customer.clear();
        await BookingResultDialog.saved(context, game: game, receipt: receipt);
      case SubmitClosed(:final message):
        await BookingResultDialog.closed(context, game: game, message: message);
      case SubmitFailed(:final message):
        AppSnack.show(context, message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BookingCubit, BookingState>(
      builder: (context, state) {
        final game = state.game;
        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: Column(
              children: [
                BookingHeader(
                  game: game,
                  onMenu: () => Navigator.of(context).maybePop(),
                  onCopy: _copy,
                  onCamera: null,
                ),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
                    children: [
                      AppCard(
                        child: Column(
                          children: [
                            CustomerRow(
                              controller: _customer,
                              game: game,
                              subDealerName: state.subDealer?.username,
                              onSubDealer: widget.isDealer ? _pickSubDealer : null,
                            ),
                            AppStyles.spacing12.verticalSpace,
                            DigitModeRow(
                              game: game,
                              digits: state.digits,
                              mode: state.mode,
                              modes: state.modes,
                              onDigits: _cubit.setDigits,
                              onMode: _cubit.setMode,
                            ),
                            AppStyles.spacing12.verticalSpace,
                            NumberInputs(
                              digits: state.digits,
                              mode: state.mode,
                              start: _start,
                              end: _end,
                              count: _count,
                              boxCount: _boxCount,
                              startFocus: _startFocus,
                            ),
                            AppStyles.spacing12.verticalSpace,
                            LskPills(game: game, digits: state.digits, onTap: _add),
                          ],
                        ),
                      ),
                      AppStyles.spacing12.verticalSpace,
                      if (state.entries.isNotEmpty)
                        Align(
                          alignment: Alignment.centerRight,
                          child: Button.tonal(
                            title: 'Clear all',
                            icon: Icons.delete_sweep_outlined,
                            color: AppColors.danger,
                            width: 132.w,
                            height: 36.h,
                            onTap: _cubit.clear,
                          ),
                        ),
                      BookingTable(entries: state.entries, onDelete: _cubit.remove),
                    ],
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: BookingBottomBar(
            game: game,
            count: state.totalCount,
            dAmount: state.totalD,
            cAmount: state.totalC,
            isSubmitting: state.isSubmitting,
            onSubmit: _submit,
          ),
        );
      },
    );
  }
}
