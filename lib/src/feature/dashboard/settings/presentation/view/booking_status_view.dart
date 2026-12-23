import 'package:management_app/import_bindings.dart';

/// Large Enable / Disable booking control for the selected game.
class BookingStatusView extends StatelessWidget {
  const BookingStatusView({super.key});

  @override
  Widget build(BuildContext context) {
    return SettingsBody(
      title: 'Enable / Disable Booking',
      content: (context, state) => _StatusEditor(
        game: state.game,
        initial: state.settings!.bookingEnabled,
        isSaving: state.isSaving,
        onSave: context.read<SettingsCubit>().setBookingEnabled,
      ),
    );
  }
}

class _StatusEditor extends StatefulWidget {
  const _StatusEditor({required this.game, required this.initial, required this.onSave, required this.isSaving});

  final Game game;
  final bool initial;
  final Future<String?> Function(bool value) onSave;
  final bool isSaving;

  @override
  State<_StatusEditor> createState() => _StatusEditorState();
}

class _StatusEditorState extends State<_StatusEditor> {
  late bool _on = widget.initial;

  Future<void> _save() async {
    final error = await widget.onSave(_on);
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop();
      AppSnack.show(context, _on ? 'Booking enabled' : 'Booking disabled');
    } else {
      AppSnack.show(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _on ? AppColors.success : AppColors.danger;

    return Column(
      children: [
        AppCard(
          title: 'Booking Status',
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 20.h),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(AppStyles.radiusButton.r),
            ),
            child: Column(
              children: [
                Icon(_on ? Icons.lock_open_rounded : Icons.lock_outline_rounded, size: 28.r, color: color),
                AppStyles.spacing8.verticalSpace,
                Text(
                  _on ? 'BOOKING OPEN' : 'BOOKING CLOSED',
                  style: AppStyles.text16Px.w800.kcolor(color).copyWith(letterSpacing: 1),
                ),
              ],
            ),
          ),
        ),
        AppStyles.spacing16.verticalSpace,
        AppCard(
          title: _on ? 'Booking is enabled' : 'Booking is disabled',
          child: Column(
            children: [
              InkWell(
                onTap: () => setState(() => _on = !_on),
                borderRadius: BorderRadius.circular(AppStyles.radiusCard.r),
                child: Container(
                  height: 76.h,
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  decoration: BoxDecoration(
                    color: AppColors.inputFill,
                    borderRadius: BorderRadius.circular(AppStyles.radiusCard.r),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _on ? 'ON' : 'OFF',
                          style: AppStyles.text20Px.w800.kcolor(color),
                        ),
                      ),
                      Transform.scale(
                        scale: 1.3,
                        child: Switch(value: _on, onChanged: (v) => setState(() => _on = v)),
                      ),
                    ],
                  ),
                ),
              ),
              AppStyles.spacing12.verticalSpace,
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(12.r),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(AppStyles.radiusButton.r),
                ),
                child: Text(
                  'When disabled, no Admin, Dealer or Sub Dealer can book numbers for ${widget.game.label}.',
                  style: AppStyles.text12Px.w500.kcolor(AppColors.textBody),
                ),
              ),
            ],
          ),
        ),
        AppStyles.spacing16.verticalSpace,
        Button.filled(title: 'Save', icon: Icons.check_rounded, isLoading: widget.isSaving, onTap: _save),
        CancelButton(enabled: !widget.isSaving),
      ],
    );
  }
}
