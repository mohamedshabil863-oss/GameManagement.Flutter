import 'package:management_app/import_bindings.dart';

/// Dropdown for any item type. [itemLabel] gives the text of an item;
/// without it `toString()` is used.
///
/// ```dart
/// CustomDropDown<ManagedUser>(
///   label: 'USER',
///   dropdownItem: state.subDealers,
///   itemLabel: (u) => u.username,
///   value: state.selectedUser,
///   onChanged: cubit.selectUser,
/// )
/// ```
class CustomDropDown<T> extends StatefulWidget {
  const CustomDropDown({
    required this.dropdownItem,
    required this.onChanged,
    this.value,
    this.itemLabel,
    this.label,
    this.hintText,
    this.errorText,
    this.enabled = true,
    super.key,
  });

  final List<T> dropdownItem;
  final T? value;
  final ValueChanged<T?> onChanged;

  /// Text shown for an item. Default: item.toString().
  final String Function(T item)? itemLabel;

  /// Small uppercase label above the field (USER, GAME, LSK...).
  final String? label;
  final String? hintText;

  /// Red message below the field (form validation).
  final String? errorText;
  final bool enabled;

  @override
  State<CustomDropDown<T>> createState() => _CustomDropDownState<T>();
}

class _CustomDropDownState<T> extends State<CustomDropDown<T>> {
  final _controller = MenuController();
  bool _isOpen = false;

  String _labelOf(T item) => widget.itemLabel?.call(item) ?? item.toString();

  void _toggle() {
    if (!widget.enabled) return;
    _controller.isOpen ? _controller.close() : _controller.open();
  }

  @override
  Widget build(BuildContext context) {
    final selected = widget.value;
    final hasError = widget.errorText != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null) ...[
          Text(
            widget.label!.toUpperCase(),
            style: AppStyles.text11Px.w700.secondary.caps,
          ),
          AppStyles.spacing6.verticalSpace,
        ],
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;

            return MenuAnchor(
              controller: _controller,
              onOpen: () => setState(() => _isOpen = true),
              onClose: () => setState(() => _isOpen = false),
              alignmentOffset: Offset(0, AppStyles.spacing6.h),
              style: MenuStyle(
                backgroundColor: const WidgetStatePropertyAll(AppColors.white),
                surfaceTintColor: const WidgetStatePropertyAll(AppColors.transparent),
                shadowColor: const WidgetStatePropertyAll(AppColors.shadowPrimary),
                elevation: const WidgetStatePropertyAll(6),
                padding: WidgetStatePropertyAll(
                  EdgeInsets.symmetric(vertical: AppStyles.spacing6.h),
                ),
                minimumSize: WidgetStatePropertyAll(Size(width, 0)),
                maximumSize: WidgetStatePropertyAll(Size(width, 280.h)),
                shape: WidgetStatePropertyAll(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppStyles.radiusInput.r),
                    side:  BorderSide(color: AppColors.border),
                  ),
                ),
              ),
              menuChildren: widget.dropdownItem.isEmpty
                  ? [
                      MenuItemButton(
                        onPressed: null,
                        child: SizedBox(
                          width: width - AppStyles.spacing32.w,
                          child: Text('No items', style: AppStyles.text14Px.w400.secondary),
                        ),
                      ),
                    ]
                  : [
                      for (final item in widget.dropdownItem)
                        _MenuItem(
                          label: _labelOf(item),
                          selected: item == selected,
                          width: width,
                          onTap: () => widget.onChanged(item),
                        ),
                    ],
              builder: (context, controller, child) => _Field(
                text: selected != null ? _labelOf(selected as T) : (widget.hintText ?? 'Select'),
                hasValue: selected != null,
                isOpen: _isOpen,
                enabled: widget.enabled,
                hasError: hasError,
                onTap: _toggle,
              ),
            );
          },
        ),
        if (hasError) ...[
          AppStyles.spacing4.verticalSpace,
          Text(widget.errorText!, style: AppStyles.text12Px.w400.danger),
        ],
      ],
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.text,
    required this.hasValue,
    required this.isOpen,
    required this.enabled,
    required this.hasError,
    required this.onTap,
  });

  final String text;
  final bool hasValue;
  final bool isOpen;
  final bool enabled;
  final bool hasError;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppStyles.radiusInput.r);
    final borderColor = hasError
        ? AppColors.danger
        : isOpen
            ? AppColors.primary
            : AppColors.transparent;

    return Material(
      color: enabled ? AppColors.inputFill : AppColors.disabledButton.withValues(alpha: 0.4),
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: borderColor, width: 1.5),
      ),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: radius,
        child: Container(
          constraints: BoxConstraints(minHeight: AppStyles.controlHeight.h),
          padding: EdgeInsets.symmetric(horizontal: AppStyles.spacing16.w),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: hasValue
                      ? AppStyles.text14Px.w500.kcolor(AppColors.textBody)
                      : AppStyles.text14Px.w400.secondary,
                ),
              ),
              AppStyles.spacing8.horizontalSpace,
              AnimatedRotation(
                turns: isOpen ? 0.5 : 0,
                duration: const Duration(milliseconds: 150),
                child: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 22.r,
                  color: enabled ? AppColors.textSecondary : AppColors.disabledButton,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({
    required this.label,
    required this.selected,
    required this.width,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final double width;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MenuItemButton(
      onPressed: onTap, // closes the menu automatically
      style: ButtonStyle(
        backgroundColor: WidgetStatePropertyAll(
          selected ? AppColors.primaryTint : AppColors.transparent,
        ),
        padding: WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: AppStyles.spacing16.w, vertical: AppStyles.spacing12.h),
        ),
      ),
      trailingIcon: selected
          ? Icon(Icons.check_rounded, size: 18.r, color: AppColors.primary)
          : null,
      child: SizedBox(
        width: width - (AppStyles.spacing32.w + (selected ? 26.r : 0)),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: selected
              ? AppStyles.text14Px.w700.primary
              : AppStyles.text14Px.w400.kcolor(AppColors.textBody),
        ),
      ),
    );
  }
}