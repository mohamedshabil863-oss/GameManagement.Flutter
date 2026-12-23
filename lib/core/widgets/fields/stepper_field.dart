import 'package:management_app/import_bindings.dart';

/// Number field with minus and plus buttons.
class StepperField extends StatelessWidget {
  const StepperField({
    super.key,
    required this.label,
    required this.controller,
    this.step = 1,
    this.min = 0,
    this.helper,
    this.suffix,
  });

  final String label;
  final TextEditingController controller;
  final int step;
  final int min;
  final String? helper;
  final String? suffix;

  void _change(int delta) {
    final current = int.tryParse(controller.text.trim()) ?? 0;
    final next = (current + delta) < min ? min : current + delta;
    controller.text = '$next';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(label),
        Container(
          height: 56.h,
          padding: EdgeInsets.symmetric(horizontal: AppStyles.spacing6.w),
          decoration: BoxDecoration(
            color: AppColors.inputFill,
            borderRadius: BorderRadius.circular(AppStyles.radiusInput.r),
          ),
          child: Row(
            children: [
              _StepButton(icon: Icons.remove_rounded, onTap: () => _change(-step)),
              Expanded(
                child: TextField(
                  controller: controller,
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: AppStyles.text18Px.w800.dark,
                  decoration: InputDecoration(
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    suffixText: suffix,
                    isDense: true,
                  ),
                ),
              ),
              _StepButton(icon: Icons.add_rounded, onTap: () => _change(step)),
            ],
          ),
        ),
        if (helper != null) FieldHelper(helper!),
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(10.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10.r),
        child: SizedBox(
          width: AppStyles.backButtonSize.r,
          height: AppStyles.backButtonSize.r,
          child: Icon(icon, size: AppStyles.iconSize.r, color: AppColors.primary),
        ),
      ),
    );
  }
}
