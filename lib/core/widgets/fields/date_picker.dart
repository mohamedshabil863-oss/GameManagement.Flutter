import 'package:management_app/import_bindings.dart';

/// Calendar used inside DateField's dialog.
/// Tapping a day returns it immediately via [onDateSelected].
class DatePickerWidget extends StatefulWidget {
  const DatePickerWidget({
    required this.selectedDate,
    required this.onDateSelected,
    this.startTime,
    this.endTime,
    super.key,
  });

  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateSelected;

  /// Earliest selectable date.
  final DateTime? startTime;

  /// Latest selectable date.
  final DateTime? endTime;

  /// Opens the app's date picker dialog. Returns the picked day or null.
  static Future<DateTime?> show(
    BuildContext context, {
    required DateTime initial,
    DateTime? startTime,
    DateTime? endTime,
  }) {
    return showDialog<DateTime>(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: AppColors.white,
          surfaceTintColor: AppColors.transparent,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppStyles.radiusCard.r),
            side: BorderSide(color: AppColors.border),
          ),
          child: DatePickerWidget(
            selectedDate: initial,
            startTime: startTime,
            endTime: endTime,
            onDateSelected: (date) => Navigator.of(context).pop(date),
          ),
        );
      },
    );
  }

  @override
  State<DatePickerWidget> createState() => DatePickerWidgetState();
}

enum _View { days, months, years }

class DatePickerWidgetState extends State<DatePickerWidget> {
  static const _weekdays = ['M', 'T', 'W', 'T', 'F', 'S', 'S']; // Monday first
  static const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

  /// Fixed (unscaled) so the year auto-scroll lands exactly.
  static const double _yearRowHeight = 44;
  static const double _yearRowGap = 8;

  late DateTime _selectedDate;

  /// First day of the month being shown.
  late DateTime _visibleMonth;
  _View _view = _View.days;

  final _yearScrollController = ScrollController();

  DateTime get _today => DateUtils.dateOnly(DateTime.now());
  DateTime? get _min => widget.startTime == null ? null : DateUtils.dateOnly(widget.startTime!);
  DateTime? get _max => widget.endTime == null ? null : DateUtils.dateOnly(widget.endTime!);

  /// Year list range: allowed range, or 5 years back to next year.
  int get _minYear => _min?.year ?? _today.year - 5;
  int get _maxYear => _max?.year ?? _today.year + 1;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateUtils.dateOnly(widget.selectedDate);
    _visibleMonth = DateTime(_selectedDate.year, _selectedDate.month);
  }

  @override
  void dispose() {
    _yearScrollController.dispose();
    super.dispose();
  }

  // Range checks

  bool _isDayDisabled(DateTime date) =>
      (_min != null && date.isBefore(_min!)) || (_max != null && date.isAfter(_max!));

  bool _isMonthDisabled(int year, int month) {
    final first = DateTime(year, month);
    final last = DateTime(year, month + 1, 0);
    return (_max != null && first.isAfter(_max!)) || (_min != null && last.isBefore(_min!));
  }

  bool get _canGoPrevious => switch (_view) {
        _View.days => _min == null || !DateTime(_visibleMonth.year, _visibleMonth.month, 0).isBefore(_min!),
        _View.months => _visibleMonth.year - 1 >= _minYear,
        _View.years => false,
      };

  bool get _canGoNext => switch (_view) {
        _View.days => _max == null || !DateTime(_visibleMonth.year, _visibleMonth.month + 1).isAfter(_max!),
        _View.months => _visibleMonth.year + 1 <= _maxYear,
        _View.years => false,
      };

  // Actions

  void _goPrevious() {
    if (!_canGoPrevious) return;
    setState(() {
      _visibleMonth = _view == _View.months
          ? DateTime(_visibleMonth.year - 1, _visibleMonth.month)
          : DateTime(_visibleMonth.year, _visibleMonth.month - 1);
    });
  }

  void _goNext() {
    if (!_canGoNext) return;
    setState(() {
      _visibleMonth = _view == _View.months
          ? DateTime(_visibleMonth.year + 1, _visibleMonth.month)
          : DateTime(_visibleMonth.year, _visibleMonth.month + 1);
    });
  }

  void _selectDate(DateTime date) {
    setState(() => _selectedDate = date);
    widget.onDateSelected(date);
  }

  void _openYears() {
    setState(() => _view = _View.years);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_yearScrollController.hasClients) return;
      final row = (_visibleMonth.year - _minYear) ~/ 3;
      final offset = (row - 1).clamp(0, 999) * (_yearRowHeight + _yearRowGap);
      _yearScrollController.jumpTo(
        offset.toDouble().clamp(0, _yearScrollController.position.maxScrollExtent),
      );
    });
  }

  // Build

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(AppStyles.spacing16.r),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeader(),
          AppStyles.spacing12.verticalSpace,
          switch (_view) {
            _View.days => _buildDays(),
            _View.months => _buildMonths(),
            _View.years => _buildYears(),
          },
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final (String title, VoidCallback? onTitleTap) = switch (_view) {
      _View.days => (
          '${DateFormat('MMMM').format(_visibleMonth)} ${_visibleMonth.year}',
          () => setState(() => _view = _View.months),
        ),
      _View.months => ('${_visibleMonth.year}', _openYears),
      _View.years => ('Select year', null),
    };

    return Row(
      children: [
        if (_view != _View.years)
          _NavButton(icon: Icons.chevron_left_rounded, onTap: _canGoPrevious ? _goPrevious : null)
        else
          _NavButton(
            icon: Icons.arrow_back_rounded,
            onTap: () => setState(() => _view = _View.months),
          ),
        Expanded(
          child: Center(
            child: InkWell(
              onTap: onTitleTap,
              borderRadius: BorderRadius.circular(AppStyles.radiusChip.r),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: AppStyles.spacing8.w, vertical: AppStyles.spacing4.h),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title, style: AppStyles.text16Px.w700.dark),
                    if (onTitleTap != null) ...[
                      AppStyles.spacing4.horizontalSpace,
                      Icon(Icons.arrow_drop_down_rounded, size: 22.r, color: AppColors.textSecondary),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        if (_view != _View.years)
          _NavButton(icon: Icons.chevron_right_rounded, onTap: _canGoNext ? _goNext : null)
        else
          SizedBox(width: 40.r),
      ],
    );
  }

  Widget _buildDays() {
    final year = _visibleMonth.year;
    final month = _visibleMonth.month;
    final leadingBlanks = DateTime(year, month).weekday - 1; // Monday = 0
    final daysInMonth = DateUtils.getDaysInMonth(year, month);
    final cellCount = ((leadingBlanks + daysInMonth) / 7).ceil() * 7;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            for (final d in _weekdays)
              Expanded(child: Center(child: Text(d, style: AppStyles.text12Px.w600.secondary))),
          ],
        ),
        AppStyles.spacing8.verticalSpace,
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: cellCount,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisExtent: 40.r,
            mainAxisSpacing: AppStyles.spacing2.h,
          ),
          itemBuilder: (context, index) {
            final day = index - leadingBlanks + 1;
            if (day < 1 || day > daysInMonth) return const SizedBox.shrink();

            final date = DateTime(year, month, day);
            return _DayCell(
              day: day,
              selected: DateUtils.isSameDay(date, _selectedDate),
              isToday: DateUtils.isSameDay(date, _today),
              enabled: !_isDayDisabled(date),
              onTap: () => _selectDate(date),
            );
          },
        ),
      ],
    );
  }

  Widget _buildMonths() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: 12,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisExtent: 44.r,
        crossAxisSpacing: AppStyles.spacing8.w,
        mainAxisSpacing: AppStyles.spacing8.h,
      ),
      itemBuilder: (context, index) {
        final month = index + 1;
        final year = _visibleMonth.year;
        return _ChoiceCell(
          label: _months[index],
          selected: _selectedDate.year == year && _selectedDate.month == month,
          enabled: !_isMonthDisabled(year, month),
          onTap: () => setState(() {
            _visibleMonth = DateTime(year, month);
            _view = _View.days;
          }),
        );
      },
    );
  }

  Widget _buildYears() {
    final count = _maxYear - _minYear + 1;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: 4 * (_yearRowHeight + _yearRowGap)),
      child: GridView.builder(
        controller: _yearScrollController,
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        itemCount: count,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisExtent: _yearRowHeight,
          crossAxisSpacing: 8,
          mainAxisSpacing: _yearRowGap,
        ),
        itemBuilder: (context, index) {
          final year = _minYear + index;
          return _ChoiceCell(
            label: '$year',
            selected: _selectedDate.year == year,
            enabled: true,
            onTap: () => setState(() {
              _visibleMonth = DateTime(year, _visibleMonth.month);
              _view = _View.months;
            }),
          );
        },
      ),
    );
  }
}

// Cells

class _NavButton extends StatelessWidget {
  const _NavButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 40.r,
      height: 40.r,
      child: IconButton(
        padding: EdgeInsets.zero,
        onPressed: onTap,
        icon: Icon(
          icon,
          size: 24.r,
          color: onTap == null ? AppColors.disabledButton : AppColors.textSecondary,
        ),
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.selected,
    required this.isToday,
    required this.enabled,
    required this.onTap,
  });

  final int day;
  final bool selected;
  final bool isToday;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textStyle = selected
        ? AppStyles.text14Px.w700.light
        : enabled
            ? AppStyles.text14Px.w500.kcolor(AppColors.textBody)
            : AppStyles.text14Px.w400.kcolor(AppColors.textSecondary.withValues(alpha: 0.4));

    return Center(
      child: InkWell(
        onTap: enabled ? onTap : null,
        customBorder: const CircleBorder(),
        child: Container(
          width: 36.r,
          height: 36.r,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: selected ? AppColors.primary : AppColors.transparent,
            border: isToday && !selected ? Border.all(color: AppColors.primary, width: 1.2) : null,
          ),
          child: Text('$day', style: textStyle),
        ),
      ),
    );
  }
}

class _ChoiceCell extends StatelessWidget {
  const _ChoiceCell({
    required this.label,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppStyles.radiusButton.r);
    return Material(
      color: selected ? AppColors.primary : AppColors.inputFill,
      borderRadius: radius,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: radius,
        child: Center(
          child: Text(
            label,
            style: selected
                ? AppStyles.text14Px.w700.light
                : enabled
                    ? AppStyles.text14Px.w500.kcolor(AppColors.textBody)
                    : AppStyles.text14Px.w400.kcolor(AppColors.textSecondary.withValues(alpha: 0.4)),
          ),
        ),
      ),
    );
  }
}